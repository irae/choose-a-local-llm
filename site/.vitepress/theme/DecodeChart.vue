<script setup>
import { computed, onMounted, onBeforeUnmount, ref } from 'vue'
import data from '../data/decode-curves.json'
import EnginePill from './EnginePill.vue'
import { ENGINES, ENGINE_SHADES } from './engines.js'

const props = defineProps({
  model: { type: String, default: '' },
  machine: { type: String, default: '' },
})

if (!props.model === !props.machine) throw new Error('DecodeChart: pass exactly one of model or machine')

const FLOOR = 8
const modelTitle = new Map(data.models.map((m) => [m.slug, m.title]))
const machineName = new Map(data.machines.map((m) => [m.slug, m.name]))
const kLabel = (d) => `${Math.round(d / 1024)}K`

const byModel = Boolean(props.machine)
const groupKey = (c) => (byModel ? c.model : c.machine)
const groupOrder = byModel ? data.models.map((m) => m.slug) : data.machines.map((m) => m.slug)
const groupName = (k) => (byModel ? modelTitle.get(k) : machineName.get(k)) || k
const colorOf = (k) => (byModel ? groupOrder.indexOf(k) % 8 : [0, 2, 3, 4][groupOrder.indexOf(k) % 4])

// A model chart has one legend group per hardware, engine, and uploader.
// Groups of one engine step through that engine's shades, in hardware display
// order then uploader order. Arms of one group differ by dash pattern and
// marker. A machine chart keeps one colour per model.
const pairMode = !byModel
const machineRank = new Map(data.machines.map((m, i) => [m.slug, i]))
const activePairs = pairMode
  ? data.pairs
      .filter((p) => data.curves.some((c) => c.model === props.model && c.points.length && c.pair === p.key))
      .sort((a, b) => (machineRank.get(a.machine) ?? 99) - (machineRank.get(b.machine) ?? 99))
  : []
const pairColorMap = new Map()
if (pairMode) {
  const cmp = (a, b) => a.localeCompare(b, 'en', { numeric: true, sensitivity: 'base' })
  const byEngine = new Map()
  for (const p of activePairs) {
    const id = ENGINES[p.server]?.id || 'llama'
    const list = byEngine.get(id)
    if (list) list.push(p)
    else byEngine.set(id, [p])
  }
  for (const [id, pairs] of byEngine) {
    const ordered = [...pairs].sort(
      (a, b) =>
        (machineRank.get(a.machine) ?? 99) - (machineRank.get(b.machine) ?? 99) ||
        cmp(a.publisher || '', b.publisher || '') ||
        cmp(a.key, b.key),
    )
    ordered.forEach((p, i) => pairColorMap.set(p.key, `dc-e-${id} dc-t-${i % ENGINE_SHADES}`))
  }
}
const pairClass = (key) => pairColorMap.get(key) || 'dc-e-llama dc-t-0'
const DASHES = ['', '8 4', '2 4', '10 3 2 3', '5 3', '14 4 2 4']
const SHAPES = ['circle', 'square', 'diamond', 'triangle', 'cross', 'flip']
const markerPath = (shape, x, y) => {
  const r = 3.4
  const f = (n) => n.toFixed(1)
  if (shape === 'square') return `M${f(x - 3)} ${f(y - 3)}h6v6h-6z`
  if (shape === 'diamond') return `M${f(x)} ${f(y - 4.4)}L${f(x + 4.4)} ${f(y)}L${f(x)} ${f(y + 4.4)}L${f(x - 4.4)} ${f(y)}z`
  if (shape === 'triangle') return `M${f(x)} ${f(y - 4.2)}L${f(x + 4)} ${f(y + 3)}L${f(x - 4)} ${f(y + 3)}z`
  if (shape === 'flip') return `M${f(x)} ${f(y + 4.2)}L${f(x + 4)} ${f(y - 3)}L${f(x - 4)} ${f(y - 3)}z`
  if (shape === 'cross') return `M${f(x - 1.4)} ${f(y - 4)}h2.8v2.6h2.6v2.8h-2.6v2.6h-2.8v-2.6h-2.6v-2.8h2.6z`
  return `M${f(x - r)} ${f(y)}a${r} ${r} 0 1 0 ${2 * r} 0a${r} ${r} 0 1 0 ${-2 * r} 0z`
}

const series = data.curves
  .filter((c) => (byModel ? c.machine === props.machine : c.model === props.model))
  .filter((c) => c.points.length)
  .map((c, i) => ({
    ...c,
    id: i,
    group: pairMode ? c.pair : groupKey(c),
    color: pairMode ? pairClass(c.pair) : `dc-c-${colorOf(groupKey(c))}`,
  }))
  .sort((a, b) => Number(a.served) + Number(a.serving) - Number(b.served) - Number(b.serving))

const armOrder = (a, b) => Number(b.serving) - Number(a.serving) || Number(b.served) - Number(a.served) || a.id - b.id

if (pairMode) {
  const armsOf = (k) => series.filter((s) => s.group === k).sort(armOrder)
  for (const k of new Set(series.map((s) => s.group))) armsOf(k).forEach((s, i) => {
    s.dash = DASHES[i % DASHES.length]
    s.shape = SHAPES[i % SHAPES.length]
  })
}

if (!series.length) throw new Error(`DecodeChart: no curves for ${props.model || props.machine}`)

const groups = pairMode
  ? activePairs.map((p) => ({
      key: p.key,
      name: machineName.get(p.machine) || p.machine,
      server: p.server,
      publisher: p.publisher,
      color: pairClass(p.key),
      arms: series.filter((s) => s.group === p.key).sort(armOrder),
    }))
  : groupOrder
      .filter((k) => series.some((s) => s.group === k))
      .map((k) => ({ key: k, name: groupName(k), color: `dc-c-${colorOf(k)}` }))

const hasCreep = series.some((s) => s.creep)
const hasServing = series.some((s) => s.serving)
const maxDepth = Math.max(...series.flatMap((s) => s.points.map((p) => p[0])))
const maxSpeed = Math.max(...series.flatMap((s) => s.points.map((p) => p[1])))
const xStep = maxDepth > 320 * 1024 ? 64 * 1024 : maxDepth > 160 * 1024 ? 32 * 1024 : 16 * 1024
const xMax = Math.ceil(maxDepth / xStep) * xStep
const yStep = maxSpeed > 80 ? 20 : maxSpeed > 40 ? 10 : 5
const yMax = Math.ceil((maxSpeed + 2) / yStep) * yStep

const root = ref(null)
const width = ref(720)
const height = computed(() => (width.value < 560 ? 240 : 300))
const pad = computed(() => ({ top: 26, right: 12, bottom: 40, left: 40 }))
const plotW = computed(() => width.value - pad.value.left - pad.value.right)
const plotH = computed(() => height.value - pad.value.top - pad.value.bottom)
const x = (d) => pad.value.left + (d / xMax) * plotW.value
const y = (v) => pad.value.top + plotH.value - (v / yMax) * plotH.value

const xTicks = computed(() => {
  const every = plotW.value / (xMax / xStep) < 44 ? 2 : 1
  const ticks = []
  for (let d = 0, i = 0; d <= xMax; d += xStep, i++) ticks.push({ d, label: i % every === 0 })
  return ticks
})
const yTicks = computed(() => {
  const ticks = []
  for (let v = 0; v <= yMax; v += yStep) ticks.push(v)
  return ticks
})

const plotted = computed(() =>
  series.map((s) => ({
    ...s,
    line: s.points.map(([d, v]) => `${x(d).toFixed(1)},${y(v).toFixed(1)}`).join(' '),
    dots: s.points.map(([d, v]) => ({ cx: x(d), cy: y(v) })),
  })),
)

const hoverSeries = ref(null)
const pinnedGroup = ref(null)
const hoverGroup = ref(null)
const activeGroup = computed(() => hoverGroup.value ?? pinnedGroup.value)
const isFocus = (s) => (hoverSeries.value != null ? hoverSeries.value === s.id : activeGroup.value != null && activeGroup.value === s.group)
const hasFocus = computed(() => hoverSeries.value != null || activeGroup.value != null)

const describe = (s) => {
  const first = s.points[0]
  const last = s.points[s.points.length - 1]
  const who = byModel ? modelTitle.get(s.model) : `${machineName.get(s.machine)} · ${s.server} · ${s.publisher}`
  return {
    who,
    arm: `${pairMode ? s.label : s.arm}${s.c ? `, alloc ${kLabel(s.c)}` : ''}${s.creep ? ' †' : ''}`,
    run: `${first[1]} tok/s at ${kLabel(first[0])} → ${last[1]} tok/s at ${kLabel(last[0])}`,
    served: s.served,
    serving: s.serving,
  }
}

const readout = computed(() => {
  if (hoverSeries.value != null) return describe(series.find((s) => s.id === hoverSeries.value))
  return null
})

const togglePin = (k) => {
  pinnedGroup.value = pinnedGroup.value === k ? null : k
  hoverGroup.value = null
}

const ariaLabel = `Decode speed against context depth for ${series.length} measured ${series.length === 1 ? 'curve' : 'curves'}${
  props.model ? ` of ${modelTitle.get(props.model) || props.model}` : ` on ${machineName.get(props.machine) || props.machine}`
}, with the ${FLOOR} tok/s usability floor marked. The table below lists every reading.`

let observer
onMounted(() => {
  const measure = () => {
    if (root.value) width.value = Math.max(300, Math.round(root.value.clientWidth))
  }
  measure()
  observer = new ResizeObserver(measure)
  observer.observe(root.value)
})
onBeforeUnmount(() => observer?.disconnect())
</script>

<template>
  <figure class="dc" :class="{ 'has-focus': hasFocus, 'is-single': hoverSeries != null }">
    <ul class="dc-legend" :class="{ 'dc-legend-pairs': pairMode }">
      <li v-for="g in groups" :key="g.key">
        <button
          type="button"
          :class="g.color"
          :aria-pressed="pinnedGroup === g.key"
          @click="togglePin(g.key)"
          @mouseenter="hoverGroup = g.key"
          @mouseleave="hoverGroup = null"
          @focus="hoverGroup = g.key"
          @blur="hoverGroup = null"
        >
          <svg v-if="pairMode" class="dc-line-key" width="22" height="10" viewBox="0 0 22 10" aria-hidden="true"><line x1="0" x2="22" y1="5" y2="5" stroke-width="2.25" stroke-linecap="round" /></svg>
          <span v-else class="dc-swatch" />{{ g.name }}<EnginePill v-if="pairMode" :server="g.server" /><span v-if="pairMode && g.publisher" class="dc-pub">{{ g.publisher }}</span>
        </button>
        <ul v-if="pairMode" class="dc-arms" :class="g.color">
          <li v-for="a in g.arms" :key="a.id" :class="{ 'is-served': a.served, 'is-serving': a.serving }" @mouseenter="hoverSeries = a.id" @mouseleave="hoverSeries = null">
            <svg width="24" height="10" viewBox="0 0 24 10" aria-hidden="true">
              <line x1="1" x2="23" y1="5" y2="5" :stroke-width="a.serving ? 3.25 : a.served ? 2.25 : 1.4" :stroke-dasharray="a.dash || null" stroke-linecap="round" />
              <path class="dc-mk" :d="markerPath(a.shape, 12, 5)" />
            </svg>
            {{ a.label }}<template v-if="a.creep"> †</template><template v-if="!a.served"> (not served)</template><span v-if="a.serving" class="dc-serving" title="The config I serve for this model file on this hardware">serving</span>
          </li>
        </ul>
      </li>
    </ul>
    <div ref="root" class="dc-plot">
      <svg :width="width" :height="height" :viewBox="`0 0 ${width} ${height}`" role="img" :aria-label="ariaLabel">
        <g class="dc-grid">
          <line v-for="v in yTicks" :key="`gy${v}`" :x1="pad.left" :x2="width - pad.right" :y1="y(v)" :y2="y(v)" />
        </g>
        <g class="dc-floor">
          <rect :x="pad.left" :y="y(FLOOR)" :width="plotW" :height="y(0) - y(FLOOR)" />
          <line :x1="pad.left" :x2="width - pad.right" :y1="y(FLOOR)" :y2="y(FLOOR)" />
          <text :x="width - pad.right" :y="y(FLOOR) - 5" text-anchor="end">{{ FLOOR }} tok/s floor</text>
        </g>
        <g class="dc-axis">
          <text v-for="v in yTicks" :key="`ty${v}`" :x="pad.left - 8" :y="y(v) + 4" text-anchor="end">{{ v }}</text>
          <template v-for="t in xTicks" :key="`tx${t.d}`">
            <text v-if="t.label" :x="x(t.d)" :y="height - pad.bottom + 17" text-anchor="middle">{{ t.d ? kLabel(t.d) : '0' }}</text>
          </template>
          <text class="dc-title" :x="pad.left - 8" :y="pad.top - 10" text-anchor="end">tok/s</text>
          <text class="dc-title" :x="width - pad.right" :y="height - 4" text-anchor="end">context depth (tokens)</text>
        </g>
        <g
          v-for="s in plotted"
          :key="s.id"
          class="dc-series"
          :class="[s.color, { 'is-served': s.served, 'is-serving': s.serving, 'is-creep': s.creep && !pairMode, 'is-focus': isFocus(s) }]"
        >
          <polyline :points="s.line" :stroke-dasharray="s.dash || null" />
          <template v-if="pairMode"><path v-for="(p, i) in s.dots" :key="i" class="dc-mk" :d="markerPath(s.shape, p.cx, p.cy)" /></template>
          <template v-else>
            <circle v-for="(p, i) in s.dots" :key="i" :cx="p.cx" :cy="p.cy" :r="s.served ? 2.6 : 2" />
          </template>
          <polyline class="dc-hit" :points="s.line" @mouseenter="hoverSeries = s.id" @mouseleave="hoverSeries = null" />
        </g>
      </svg>
    </div>
    <p class="dc-readout" aria-live="polite">
      <template v-if="readout">
        <b>{{ readout.who }}</b> {{ readout.arm }}<template v-if="readout.serving"> (the config I serve)</template><template v-else-if="readout.served"> (served)</template>: {{ readout.run }}
      </template>
      <template v-else-if="series.length > 1">Point at a line, or pick a {{ byModel ? 'model' : 'hardware, engine, and uploader group' }}, to isolate it.</template>
    </p>
    <figcaption class="dc-key">
      <template v-if="pairMode">Groups that share an engine use four shades of that engine, in hardware then uploader order. Dash pattern and marker shape tell arms of one group apart.<template v-if="hasServing"> The heaviest solid line, tagged serving, is the config I serve.</template> Heavy lines are served configs; light lines are other arms<template v-if="hasCreep">; † marks an earlier-method curve</template>. Shaded band: below the {{ FLOOR }} tok/s floor.</template>
      <template v-else><template v-if="hasServing">The heaviest lines are the configs I serve. </template>Heavy lines are served configs; light lines are other arms<template v-if="hasCreep">; dashed lines are † earlier-method curves</template>. Shaded band: below the {{ FLOOR }} tok/s floor.</template>
    </figcaption>
  </figure>
</template>
