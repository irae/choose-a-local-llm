// Monograms are plain letters, not the engines' logos. `mlx` is the old data
// name of mlx_lm.server. `id` identifies the engine's shade tokens.
export const ENGINES = {
  'llama-server': { id: 'llama', mark: 'll', shades: 6 },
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
    const { id, shades = 4 } = ENGINES[p.server] || ENGINES['llama-server']
    const i = counts.get(id) || 0
    if (i >= shades) throw new Error(`Not enough ${id} palette shades for ${p.key}`)
    colors.set(p.key, `dc-e-${id} dc-t-${i}`)
    counts.set(id, i + 1)
  }
  return colors
}
