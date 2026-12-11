// Monograms are plain letters, not the engines' logos. `mlx` is the old data
// name of mlx_lm.server. `id` is the suffix of the `--e-<id>-0..3` tokens.
export const ENGINE_SHADES = 4
export const MODEL_HUES = 10
export const MODEL_SHADES = 5
export const ENGINES = {
  'llama-server': { id: 'llama', mark: 'll', variants: { mac: 'llama-mac' } },
  strata: { id: 'strata', mark: 'St' },
  'prism-llama': { id: 'prism', mark: 'pr' },
  'mlx_lm.server': { id: 'mlx', mark: 'mx' },
  omlx: { id: 'omlx', mark: 'om' },
  lms: { id: 'lms', mark: 'lm' },
  basalt: { id: 'basalt', mark: 'Ba' },
}

export const engineId = (server, variant = '') => {
  const e = ENGINES[server]
  return (variant && e?.variants?.[variant]) || e?.id || 'llama'
}

const ALT_HUES = [
  { hue: 1 },
  { hue: 0, clash: 'lms' },
  { hue: 7, clash: 'strata' },
  { hue: 4, clash: 'prism' },
  { hue: 9, clash: 'mlx' },
  { hue: 8, clash: 'llama-mac' },
]

export function fileColors(files) {
  const onPage = new Set(files.map((f) => engineId(f.server, f.variant)))
  const alts = ALT_HUES.filter((a) => !a.clash || !onPage.has(a.clash))
  const taken = new Set()
  const colors = new Map()
  let next = 0
  for (const f of files) {
    const id = engineId(f.server, f.variant)
    if (!taken.has(id)) {
      taken.add(id)
      colors.set(f.file, `dc-e-${id} dc-t-0`)
    } else {
      colors.set(f.file, `dc-m-${alts[next % alts.length].hue} dc-s-0`)
      next += 1
    }
  }
  return colors
}

export const engineGroupKey = (machine, server, publisher) => `${machine}|${server}|${publisher}`

export function engineGroupColors(pairs, machineRank, chartKeys = new Set()) {
  const cmp = (a, b) => a.localeCompare(b, 'en', { numeric: true, sensitivity: 'base' })
  const colors = new Map()
  const counts = new Map()
  const ordered = [...pairs].sort(
    (a, b) =>
      Number(chartKeys.has(b.key)) - Number(chartKeys.has(a.key)) ||
      machineRank(a.machine) - machineRank(b.machine) ||
      cmp(a.publisher || '', b.publisher || '') ||
      cmp(a.key, b.key),
  )
  for (const p of ordered) {
    const id = engineId(p.server, p.variant)
    const i = counts.get(id) || 0
    colors.set(p.key, `dc-e-${id} dc-t-${i % ENGINE_SHADES}`)
    counts.set(id, i + 1)
  }
  return colors
}
