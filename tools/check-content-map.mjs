#!/usr/bin/env node
// Checks the root CONTENT-MAP.md against tools/gen-tables.mjs, site/ and
// data/. It changes nothing and uses no environment variables. Exit 1
// on a mismatch; warnings do not fail the check.
//
// From the repository root: node tools/check-content-map.mjs
//
// Checks, in order:
//   1. every writeBlock, writeOptionalBlock and applyBlock call: its marker
//      is in the map and the row names its block identifier, or the map
//      names the unresolved call; the map lists no unknown markers
//   2. the gen: start markers in site/**/*.md match the generator's markers
//   3. backticked .md, .json, .csv, .mjs and .html paths under site/, data/,
//      docs/, tools/ and benchmarks/ exist (<...> placeholders are wildcards)
//   4. MENDEL_SLUGS and MENDEL_SPECS have the same keys and cover every
//      local run in benchmarks/mendel/results{,-guided}.csv
//   5. every data/binaries.json entry has a generated site/files/<id>.md
//   6. in data/setups/*/models.json, each EvalPlus run and curve names a
//      model in its setup, and each EvalPlus row reference exists; each
//      non-retired row with a spec matches a model's rowMatch prefix and
//      warns if its spec matches no data/binaries.json entry

import { readFileSync, existsSync, globSync } from 'node:fs'

const GEN = 'tools/gen-tables.mjs'
const MAP = 'CONTENT-MAP.md'
const src = readFileSync(GEN, 'utf8')
const map = readFileSync(MAP, 'utf8')
const errors = []
const warnings = []

const markerName = (s) => s.match(/<!-- gen:(.+?):(?:start|end) -->/)?.[1]
const consts = new Map()
for (const m of src.matchAll(/const (\w+) = '(<!-- gen:[^']+ -->)'/g)) consts.set(m[1], markerName(m[2]))

function callsOf(name) {
  const out = []
  const re = new RegExp(`\\b${name}\\(`, 'g')
  for (const m of src.matchAll(re)) {
    if (src.slice(Math.max(0, m.index - 9), m.index) === 'function ') continue
    const line = src.slice(0, m.index).split('\n').length
    let depth = 1
    let i = m.index + m[0].length
    let arg = ''
    const args = []
    for (; i < src.length && depth > 0; i++) {
      const c = src[i]
      if (c === '(' || c === '[' || c === '{') depth++
      if (c === ')' || c === ']' || c === '}') depth--
      if (depth === 0) break
      if (c === ',' && depth === 1) { args.push(arg.trim()); arg = '' } else arg += c
    }
    if (arg.trim()) args.push(arg.trim())
    out.push({ line, text: src.slice(m.index, i + 1).replace(/\s+/g, ' '), args })
  }
  return out
}

const calls = []
for (const name of ['writeBlock', 'writeOptionalBlock', 'applyBlock']) {
  for (const c of callsOf(name)) {
    const blockIndex = name === 'applyBlock' ? 3 : 2
    calls.push({ ...c, marker: c.args[1], block: c.args[blockIndex] })
  }
}

const resolve = (expr = '') => {
  const lit = expr.match(/^'([^']+)'$/)?.[1]
  if (lit) return markerName(lit) || (/^[\w:-]+$/.test(lit) ? lit : null)
  return consts.get(expr) || null
}
const ident = (expr) => expr.match(/^[A-Za-z_$][\w$]*/)?.[0] || expr

const mapRows = map.split('\n').filter((l) => /^\| `gen:/.test(l))
const mapMarkers = new Map()
for (const row of mapRows) {
  const name = row.match(/^\| `gen:([^`]+)`/)[1]
  const cells = row.split('|').map((s) => s.trim())
  const codes = [...cells[3].matchAll(/`([^`]+)`/g)].map((m) => m[1])
  mapMarkers.set(name, [...(mapMarkers.get(name) || []), ...codes])
}

const generatorMarkers = new Set()

for (const c of calls) {
  const name = resolve(c.marker)
  if (!name) {
    if (!map.includes(`\`${c.text}\``)) {
      errors.push(`${GEN}:${c.line}: the marker of \`${c.text}\` cannot be resolved; name that call in ${MAP} under "Calls the check script cannot resolve"`)
    }
    continue
  }
  generatorMarkers.add(name)
  const id = ident(c.block || '')
  if (!mapMarkers.has(name)) {
    errors.push(`${GEN}:${c.line}: writes \`gen:${name}\` and ${MAP} has no row for it; add one to "Generated blocks"`)
  } else if (!mapMarkers.get(name).includes(id)) {
    errors.push(`${GEN}:${c.line}: writes \`gen:${name}\` from \`${id}\`; the ${MAP} row for that marker names ${mapMarkers.get(name).map((s) => `\`${s}\``).join(', ')}; add \`${id}\` to its "Generator call" cell`)
  }
}
for (const name of mapMarkers.keys()) {
  if (!generatorMarkers.has(name)) errors.push(`${MAP} lists \`gen:${name}\` and ${GEN} never writes it; remove the row or fix the name`)
}

const pageMarkers = new Map()
for (const file of globSync('site/**/*.md')) {
  for (const m of readFileSync(file, 'utf8').matchAll(/<!-- gen:(.+?):start -->/g)) {
    pageMarkers.set(m[1], [...(pageMarkers.get(m[1]) || []), file])
  }
}
for (const [name, files] of pageMarkers) {
  if (!generatorMarkers.has(name)) errors.push(`${files[0]}: carries \`gen:${name}\`, which ${GEN} never writes; the block is stale forever. Remove it or add the call`)
}
for (const name of generatorMarkers) {
  if (!pageMarkers.has(name)) errors.push(`${GEN} writes \`gen:${name}\` and no page under site/ carries it`)
}

const pathPattern = /`((?:site|data|docs|tools|benchmarks)\/[^`\s]+)`/g
const seen = new Set()
for (const m of map.matchAll(pathPattern)) {
  let p = m[1].replace(/[,.;:]+$/, '')
  if (seen.has(p) || !/\.(md|json|csv|mjs|html)$/.test(p)) continue
  seen.add(p)
  const glob = p.replace(/<[^>]+>/g, '*')
  if (!globSync(glob).length) errors.push(`${MAP} names \`${p}\` and no such file exists`)
}

const keysOf = (name) => {
  const body = src.match(new RegExp(`const ${name} = (\\{[\\s\\S]*?\\n\\})`))?.[1]
  if (!body) { errors.push(`${GEN}: no \`${name}\` map found`); return [] }
  return Object.keys(eval(`(${body})`))
}
const slugs = keysOf('MENDEL_SLUGS')
const specs = keysOf('MENDEL_SPECS')
for (const k of slugs) if (!specs.includes(k)) errors.push(`${GEN}: MENDEL_SLUGS has "${k}" and MENDEL_SPECS does not; add its spec`)
for (const k of specs) if (!slugs.includes(k)) errors.push(`${GEN}: MENDEL_SPECS has "${k}" and MENDEL_SLUGS does not; add its page slug`)

function parseCsv(text) {
  const rows = []
  let row = [], field = '', inQ = false
  for (let i = 0; i < text.length; i++) {
    const c = text[i]
    if (inQ) {
      if (c === '"') { if (text[i + 1] === '"') { field += '"'; i++ } else inQ = false } else field += c
    } else if (c === '"') inQ = true
    else if (c === ',') { row.push(field); field = '' }
    else if (c === '\n') { row.push(field); rows.push(row); row = []; field = '' }
    else if (c !== '\r') field += c
  }
  if (field !== '' || row.length) { row.push(field); rows.push(row) }
  const header = rows.shift()
  return rows.filter((r) => r.length > 1).map((r) => Object.fromEntries(header.map((h, i) => [h, r[i] ?? ''])))
}
for (const csv of ['benchmarks/mendel/results.csv', 'benchmarks/mendel/results-guided.csv']) {
  if (!existsSync(csv)) continue
  const local = parseCsv(readFileSync(csv, 'utf8')).filter((r) => r.local === 'True')
  for (const model of new Set(local.map((r) => r.model))) {
    if (!slugs.includes(model)) errors.push(`${csv}: local run "${model}" has no MENDEL_SLUGS entry in ${GEN}; no model page lists it`)
    if (!specs.includes(model)) errors.push(`${csv}: local run "${model}" has no MENDEL_SPECS entry in ${GEN}; the generator will fail`)
  }
}

const binaries = JSON.parse(readFileSync('data/binaries.json', 'utf8'))
const key = (s) => ['base', 'quant', 'publisher', 'server'].map((k) => s?.[k] || '').join('|')
const binaryKeys = new Set(binaries.flatMap((b) => [b.spec.quant, ...(b.quantAliases || [])].map((q) => key({ ...b.spec, quant: q }))))
for (const b of binaries) {
  const page = `site/files/${b.id}.md`
  if (!existsSync(page)) errors.push(`data/binaries.json: "${b.id}" has no ${page}; run npm run docs:tables to generate the missing page`)
}
for (const file of globSync('data/setups/*/models.json')) {
  const data = JSON.parse(readFileSync(file, 'utf8'))
  const models = Object.keys(data.models || {})
  for (const r of data.evalplusRuns || []) {
    if (!models.includes(r.slug)) errors.push(`${file}: evalplusRuns "${r.model}" has slug "${r.slug}", not a models.<slug> of this setup`)
    if (r.row && !data.rows.find((x) => x.id === r.row)) errors.push(`${file}: evalplusRuns "${r.model}" names row "${r.row}", which does not exist`)
  }
  for (const c of data.curves || []) {
    if (!models.includes(c.model)) errors.push(`${file}: curves "${c.arm}" has model "${c.model}", not a models.<slug> of this setup`)
  }
  for (const r of data.rows) {
    if (r.retired || !r.spec) continue
    if (!models.some((s) => r.config.startsWith(data.models[s].rowMatch))) errors.push(`${file}: row "${r.id}" matches no models.<slug>.rowMatch; no model page lists its configuration`)
    if (!binaryKeys.has(key(r.spec))) warnings.push(`${file}: row "${r.id}" (${key(r.spec)}) matches no data/binaries.json entry; its config cell has no file link and no file page holds it`)
  }
}

for (const w of warnings) console.warn(`warning: ${w}`)
if (errors.length) {
  console.error(`${MAP} does not match ${GEN} or the pages:`)
  for (const e of errors) console.error('  ' + e)
  process.exit(1)
}
console.log(`${MAP} matches ${GEN}: ${calls.length} block calls, ${generatorMarkers.size} markers, ${pageMarkers.size} on pages`)
