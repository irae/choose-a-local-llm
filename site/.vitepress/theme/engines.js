// Monograms are plain letters, not the engines' logos. `mlx` is the old data
// name of mlx_lm.server. `id` is the suffix of the `--e-<id>-0..3` tokens.
export const ENGINE_SHADES = 4
export const MODEL_HUES = 10
export const MODEL_SHADES = 5
export const ENGINES = {
  'llama-server': { id: 'llama', mark: 'll' },
  strata: { id: 'strata', mark: 'St' },
  'prism-llama': { id: 'prism', mark: 'pr' },
  'mlx_lm.server': { id: 'mlx', mark: 'mx' },
  omlx: { id: 'omlx', mark: 'om' },
  lms: { id: 'lms', mark: 'lm' },
  basalt: { id: 'basalt', mark: 'Ba' },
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
    const id = ENGINES[p.server]?.id || 'llama'
    const i = counts.get(id) || 0
    colors.set(p.key, `dc-e-${id} dc-t-${i % ENGINE_SHADES}`)
    counts.set(id, i + 1)
  }
  return colors
}
