<script setup>
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import data from '../data/qwen4-full-ram-placement.json'
import EnginePill from './EnginePill.vue'
import { ENGINES } from './engines.js'

const FLOOR = 8
const X0 = 4050
const X1 = 260081
const ALL_XTICKS = [4080, 16384, 65536, 131072, 260081]

const fmt = new Intl.NumberFormat('en', { maximumFractionDigits: 1 })
const fmtInt = new Intl.NumberFormat('en')
const kLabel = (v) => `${v === 260081 ? 260 : Math.round(v / 1024)}K`

const markerPath = (shape, x, y) => {
  const f = (n) => n.toFixed(1)
  if (shape === 'square') return `M${f(x - 3.1)} ${f(y - 3.1)}h6.2v6.2h-6.2z`
  if (shape === 'diamond') return `M${f(x)} ${f(y - 4.5)}L${f(x + 4.5)} ${f(y)}L${f(x)} ${f(y + 4.5)}L${f(x - 4.5)} ${f(y)}z`
  return `M${f(x - 3.7)} ${f(y)}a3.7 3.7 0 1 0 7.4 0a3.7 3.7 0 1 0 -7.4 0z`
}

const series = data.depthSeries.map((s) => ({
  ...s,
  colorClass: `dc-e-${ENGINES[s.server]?.id || 'llama'}${s.tone ? ` dc-t-${s.tone}` : ''}`,
  allPoints: s.segments.flat(),
}))

const prefillBox = ref(null)
const decodeBox = ref(null)
const prefillW = ref(460)
const decodeW = ref(460)
const height = 236
const pad = { top: 22, right: 16, bottom: 34, left: 48 }

const xPos = (v, w) => {
  const plotW = w - pad.left - pad.right
  return pad.left + ((Math.log2(v) - Math.log2(X0)) / (Math.log2(X1) - Math.log2(X0))) * plotW
}

const yPos = (v, ymax) => {
  const plotH = height - pad.top - pad.bottom
  return pad.top + plotH - (v / ymax) * plotH
}

const xTicksFor = (w) => (w < 380 ? [4080, 16384, 65536, 260081] : ALL_XTICKS)

const buildPlot = (metric, ymax, w) =>
  series.map((s) => ({
    ...s,
    polylines: s.segments.map((seg) =>
      seg.map((p) => `${xPos(p.tokens, w).toFixed(1)},${yPos(p[metric], ymax).toFixed(1)}`).join(' '),
    ),
    points: s.allPoints.map((p) => ({
      ...p,
      cx: xPos(p.tokens, w),
      cy: yPos(p[metric], ymax),
    })),
  }))

const prefillPlot = computed(() => buildPlot('prefill', 3000, prefillW.value))
const decodePlot = computed(() => buildPlot('decode', 120, decodeW.value))

const pinnedId = ref(null)
const hoverId = ref(null)
const activePoint = ref(null)

const focusSeriesId = computed(() => activePoint.value?.seriesId ?? hoverId.value ?? pinnedId.value)
const hasFocus = computed(() => focusSeriesId.value != null)
const focusTokens = computed(() => activePoint.value?.point.tokens ?? null)

const togglePin = (id) => {
  pinnedId.value = pinnedId.value === id ? null : id
  hoverId.value = null
}

const readout = computed(() => {
  if (activePoint.value) {
    const { seriesObj, point } = activePoint.value
    const extra = point.note ? ` · ${point.note}` : point.recallPass ? ' · exact recall pass' : ''
    return {
      who: seriesObj.shortLabel,
      detail: `${fmtInt.format(point.tokens)} tokens: ${fmt.format(point.prefill)} tok/s prefill, ${fmt.format(point.decode)} tok/s decode${extra}`,
    }
  }
  if (focusSeriesId.value) {
    const s = series.find((x) => x.id === focusSeriesId.value)
    if (s) {
      const last = s.allPoints[s.allPoints.length - 1]
      return {
        who: s.shortLabel,
        detail: `at ${fmtInt.format(last.tokens)} tokens: ${fmt.format(last.prefill)} tok/s prefill, ${fmt.format(last.decode)} tok/s decode`,
      }
    }
  }
  return null
})

let observer
onMounted(() => {
  const measure = () => {
    if (prefillBox.value) prefillW.value = Math.max(280, Math.round(prefillBox.value.clientWidth))
    if (decodeBox.value) decodeW.value = Math.max(280, Math.round(decodeBox.value.clientWidth))
  }
  measure()
  observer = new ResizeObserver(measure)
  if (prefillBox.value) observer.observe(prefillBox.value)
  if (decodeBox.value) observer.observe(decodeBox.value)
})
onBeforeUnmount(() => observer?.disconnect())
</script>

<template>
  <figure class="dc pc" :class="{ 'has-focus': hasFocus }">
    <ul class="dc-legend pc-legend" aria-label="Series filter">
      <li v-for="s in series" :key="s.id">
        <button
          type="button"
          :class="s.colorClass"
          :aria-pressed="pinnedId === s.id"
          @click="togglePin(s.id)"
          @mouseenter="hoverId = s.id"
          @mouseleave="hoverId = null"
          @focus="hoverId = s.id"
          @blur="hoverId = null"
        >
          <svg class="dc-line-key" width="24" height="10" viewBox="0 0 24 10" aria-hidden="true">
            <line
              x1="1"
              x2="23"
              y1="5"
              y2="5"
              :stroke-width="s.id === 'strata-full' ? 2.4 : 1.9"
              :stroke-dasharray="s.dash || null"
              stroke-linecap="round"
            />
            <path class="pc-mk" :d="markerPath(s.shape, 12, 5)" />
          </svg>
          <EnginePill :server="s.server" />
          <span class="pc-legend-label">{{ s.label }}</span>
        </button>
      </li>
    </ul>

    <div class="pc-pair">
      <section class="pc-panel">
        <div class="pc-head">
          <h3>Cold prefill throughput</h3>
          <span class="pc-units">tok/s · log depth · higher is better</span>
        </div>
        <div ref="prefillBox" class="dc-plot">
          <svg
            :width="prefillW"
            :height="height"
            :viewBox="`0 0 ${prefillW} ${height}`"
            role="img"
            aria-label="Cold prefill throughput versus prompt depth from 4K to 260K tokens for pinned-RAM Strata, 6 GiB pool Strata, and llama.cpp on RTX 5060 Ti 16 GB."
          >
            <g class="dc-grid">
              <line
                v-for="v in [0, 1000, 2000, 3000]"
                :key="`pgy-${v}`"
                :x1="pad.left"
                :x2="prefillW - pad.right"
                :y1="yPos(v, 3000)"
                :y2="yPos(v, 3000)"
              />
              <line
                v-for="t in xTicksFor(prefillW)"
                :key="`pgx-${t}`"
                class="pc-grid-v"
                :x1="xPos(t, prefillW)"
                :x2="xPos(t, prefillW)"
                :y1="pad.top"
                :y2="height - pad.bottom"
              />
            </g>
            <line
              v-if="focusTokens != null"
              class="pc-guide"
              :x1="xPos(focusTokens, prefillW)"
              :x2="xPos(focusTokens, prefillW)"
              :y1="pad.top"
              :y2="height - pad.bottom"
            />
            <g class="dc-axis">
              <text
                v-for="v in [0, 1000, 2000, 3000]"
                :key="`pty-${v}`"
                :x="pad.left - 8"
                :y="yPos(v, 3000) + 4"
                text-anchor="end"
              >
                {{ fmtInt.format(v) }}
              </text>
              <text
                v-for="(t, i) in xTicksFor(prefillW)"
                :key="`ptx-${t}`"
                :x="xPos(t, prefillW)"
                :y="height - pad.bottom + 17"
                :text-anchor="i === 0 ? 'start' : i === xTicksFor(prefillW).length - 1 ? 'end' : 'middle'"
              >
                {{ kLabel(t) }}
              </text>
              <text class="dc-title" :x="pad.left - 8" :y="pad.top - 8" text-anchor="end">tok/s</text>
              <text class="dc-title" :x="prefillW - pad.right" :y="height - 2" text-anchor="end">cold prompt depth</text>
            </g>
            <g
              v-for="s in prefillPlot"
              :key="`ps-${s.id}`"
              class="dc-series pc-series"
              :class="[s.colorClass, { 'is-primary': s.id === 'strata-full', 'is-focus': focusSeriesId === s.id }]"
            >
              <polyline
                v-for="(pts, idx) in s.polylines"
                :key="idx"
                :points="pts"
                :stroke-dasharray="s.dash || null"
              />
              <g
                v-for="p in s.points"
                :key="p.tokens"
                class="pc-pt"
                tabindex="0"
                role="button"
                :aria-label="`${s.shortLabel}, ${fmtInt.format(p.tokens)} tokens, ${fmt.format(p.prefill)} tok/s prefill, ${fmt.format(p.decode)} tok/s decode`"
                @mouseenter="activePoint = { seriesId: s.id, seriesObj: s, point: p }"
                @mouseleave="activePoint = null"
                @focus="activePoint = { seriesId: s.id, seriesObj: s, point: p }"
                @blur="activePoint = null"
              >
                <circle class="pc-hit" :cx="p.cx" :cy="p.cy" r="10" />
                <path class="pc-mk" :d="markerPath(s.shape, p.cx, p.cy)" />
                <title>{{ s.shortLabel }} · {{ fmtInt.format(p.tokens) }} tokens · {{ fmt.format(p.prefill) }} tok/s prefill</title>
              </g>
            </g>
          </svg>
        </div>
        <p class="pc-peek">At 260K: <strong>2,287.6</strong> vs <strong>1,192.7</strong> vs <strong>597.9</strong> tok/s</p>
      </section>

      <section class="pc-panel">
        <div class="pc-head">
          <h3>Decode throughput</h3>
          <span class="pc-units">tok/s · 128 output tokens · higher is better</span>
        </div>
        <div ref="decodeBox" class="dc-plot">
          <svg
            :width="decodeW"
            :height="height"
            :viewBox="`0 0 ${decodeW} ${height}`"
            role="img"
            aria-label="Decode throughput versus prompt depth from 4K to 260K tokens for pinned-RAM Strata, 6 GiB pool Strata, and llama.cpp on RTX 5060 Ti 16 GB, with the 8 tok/s usability floor marked."
          >
            <g class="dc-grid">
              <line
                v-for="v in [0, 30, 60, 90, 120]"
                :key="`dgy-${v}`"
                :x1="pad.left"
                :x2="decodeW - pad.right"
                :y1="yPos(v, 120)"
                :y2="yPos(v, 120)"
              />
              <line
                v-for="t in xTicksFor(decodeW)"
                :key="`dgx-${t}`"
                class="pc-grid-v"
                :x1="xPos(t, decodeW)"
                :x2="xPos(t, decodeW)"
                :y1="pad.top"
                :y2="height - pad.bottom"
              />
            </g>
            <g class="dc-floor">
              <rect
                :x="pad.left"
                :y="yPos(FLOOR, 120)"
                :width="decodeW - pad.left - pad.right"
                :height="yPos(0, 120) - yPos(FLOOR, 120)"
              />
              <line :x1="pad.left" :x2="decodeW - pad.right" :y1="yPos(FLOOR, 120)" :y2="yPos(FLOOR, 120)" />
              <text :x="decodeW - pad.right" :y="yPos(FLOOR, 120) - 4" text-anchor="end">{{ FLOOR }} tok/s floor</text>
            </g>
            <line
              v-if="focusTokens != null"
              class="pc-guide"
              :x1="xPos(focusTokens, decodeW)"
              :x2="xPos(focusTokens, decodeW)"
              :y1="pad.top"
              :y2="height - pad.bottom"
            />
            <g class="dc-axis">
              <text
                v-for="v in [0, 30, 60, 90, 120]"
                :key="`dty-${v}`"
                :x="pad.left - 8"
                :y="yPos(v, 120) + 4"
                text-anchor="end"
              >
                {{ v }}
              </text>
              <text
                v-for="(t, i) in xTicksFor(decodeW)"
                :key="`dtx-${t}`"
                :x="xPos(t, decodeW)"
                :y="height - pad.bottom + 17"
                :text-anchor="i === 0 ? 'start' : i === xTicksFor(decodeW).length - 1 ? 'end' : 'middle'"
              >
                {{ kLabel(t) }}
              </text>
              <text class="dc-title" :x="pad.left - 8" :y="pad.top - 8" text-anchor="end">tok/s</text>
              <text class="dc-title" :x="decodeW - pad.right" :y="height - 2" text-anchor="end">cold prompt depth</text>
            </g>
            <g
              v-for="s in decodePlot"
              :key="`ds-${s.id}`"
              class="dc-series pc-series"
              :class="[s.colorClass, { 'is-primary': s.id === 'strata-full', 'is-focus': focusSeriesId === s.id }]"
            >
              <polyline
                v-for="(pts, idx) in s.polylines"
                :key="idx"
                :points="pts"
                :stroke-dasharray="s.dash || null"
              />
              <g
                v-for="p in s.points"
                :key="p.tokens"
                class="pc-pt"
                tabindex="0"
                role="button"
                :aria-label="`${s.shortLabel}, ${fmtInt.format(p.tokens)} tokens, ${fmt.format(p.decode)} tok/s decode, ${fmt.format(p.prefill)} tok/s prefill`"
                @mouseenter="activePoint = { seriesId: s.id, seriesObj: s, point: p }"
                @mouseleave="activePoint = null"
                @focus="activePoint = { seriesId: s.id, seriesObj: s, point: p }"
                @blur="activePoint = null"
              >
                <circle class="pc-hit" :cx="p.cx" :cy="p.cy" r="10" />
                <path class="pc-mk" :d="markerPath(s.shape, p.cx, p.cy)" />
                <title>{{ s.shortLabel }} · {{ fmtInt.format(p.tokens) }} tokens · {{ fmt.format(p.decode) }} tok/s decode</title>
              </g>
            </g>
          </svg>
        </div>
        <p class="pc-peek">At 260K: <strong>87.8</strong> vs <strong>72.5</strong> vs <strong>24.5</strong> tok/s</p>
      </section>
    </div>

    <p class="dc-readout" aria-live="polite">
      <template v-if="readout"><b>{{ readout.who }}</b> — {{ readout.detail }}</template>
      <template v-else>Hover or tab to any point, or click a series above to isolate it across both charts.</template>
    </p>
    <figcaption class="dc-key">
      Lines connect measured rungs only. The 4K and 16K llama.cpp marks come from the earlier shallow scout (no 160K rung); the 6 GiB Strata pool series has no matched 32K or 64K rung. All runs use the same Unsloth UD-IQ3_S weights on RTX 5060 Ti 16 GB.
    </figcaption>
  </figure>
</template>
