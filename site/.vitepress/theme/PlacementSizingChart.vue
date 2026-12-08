<script setup>
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import data from '../data/qwen4-full-ram-placement.json'
import EnginePill from './EnginePill.vue'

const FULL_X0 = 0.85
const FULL_X1 = 9.18
const ZOOM_X0 = 8.2
const ZOOM_X1 = 9.06
const CUTOFF_GIB = 8.675
const YMAX_PREFILL = 2600
const YMAX_DECODE = 130
const YGRID = [
  { prefill: 0, decode: 0 },
  { prefill: 1000, decode: 50 },
  { prefill: 2000, decode: 100 },
]
const FULL_XTICKS = [1, 2, 3, 4, 5, 6, 7, 8, 9]
const ZOOM_XTICKS = [8.25, 8.5, 8.75, 9.01]

const fmt = new Intl.NumberFormat('en', { maximumFractionDigits: 1 })
const fmtInt = new Intl.NumberFormat('en')

const diamondPath = (x, y, r = 4.2) => {
  const f = (n) => n.toFixed(1)
  return `M${f(x)} ${f(y - r)}L${f(x + r)} ${f(y)}L${f(x)} ${f(y + r)}L${f(x - r)} ${f(y)}z`
}

const sizing = data.sizing
const toPoint = (m) => ({
  ...m,
  gib: m.cacheBytes ? m.cacheBytes / 1073741824 : m.cacheMib / 1024,
})
const points = sizing.matched.map(toPoint)
const finePoints = points.filter((p) => p.tier === 'fine')
const downgradedPoints = (sizing.downgraded || []).map(toPoint)
const winnerGib = sizing.winnerCacheMib / 1024

const fullBox = ref(null)
const zoomBox = ref(null)
const fullW = ref(460)
const zoomW = ref(460)
const height = 248
const pad = { top: 34, right: 44, bottom: 36, left: 48 }

const xMap = (gib, x0, x1, w) => pad.left + ((gib - x0) / (x1 - x0)) * (w - pad.left - pad.right)
const yPrefill = (v) => pad.top + (height - pad.top - pad.bottom) - (v / YMAX_PREFILL) * (height - pad.top - pad.bottom)
const yDecode = (v) => pad.top + (height - pad.top - pad.bottom) - (v / YMAX_DECODE) * (height - pad.top - pad.bottom)
const baseY = yPrefill(0)

const fullTicks = computed(() => (fullW.value < 420 ? [1, 3, 5, 7, 9] : FULL_XTICKS))
const zoomTicks = computed(() => (zoomW.value < 410 ? [8.25, 8.5, 9.01] : ZOOM_XTICKS))

const fullPlotted = computed(() =>
  points.map((p) => ({
    ...p,
    cx: xMap(p.gib, FULL_X0, FULL_X1, fullW.value),
    cyP: yPrefill(p.prefill),
    cyD: yDecode(p.decode),
  })),
)
const fullPrefillLine = computed(() => fullPlotted.value.map((p) => `${p.cx.toFixed(1)},${p.cyP.toFixed(1)}`).join(' '))
const fullDecodeLine = computed(() => fullPlotted.value.map((p) => `${p.cx.toFixed(1)},${p.cyD.toFixed(1)}`).join(' '))
const fullZoomLeft = computed(() => xMap(ZOOM_X0, FULL_X0, FULL_X1, fullW.value))
const fullZoomRight = computed(() => xMap(ZOOM_X1, FULL_X0, FULL_X1, fullW.value))
const fullCutoffX = computed(() => xMap(CUTOFF_GIB, FULL_X0, FULL_X1, fullW.value))
const fullWinnerX = computed(() => xMap(winnerGib, FULL_X0, FULL_X1, fullW.value))

const zoomPlotted = computed(() =>
  finePoints.map((p) => ({
    ...p,
    cx: xMap(p.gib, ZOOM_X0, ZOOM_X1, zoomW.value),
    cyP: yPrefill(p.prefill),
    cyD: yDecode(p.decode),
  })),
)
const zoomDowngraded = computed(() =>
  downgradedPoints.map((p) => ({
    ...p,
    cx: xMap(p.gib, ZOOM_X0, ZOOM_X1, zoomW.value),
    cyP: yPrefill(p.prefill),
    cyD: yDecode(p.decode),
  })),
)
const zoomPrefillLine = computed(() => zoomPlotted.value.map((p) => `${p.cx.toFixed(1)},${p.cyP.toFixed(1)}`).join(' '))
const zoomDecodeLine = computed(() => zoomPlotted.value.map((p) => `${p.cx.toFixed(1)},${p.cyD.toFixed(1)}`).join(' '))
const zoomWinnerX = computed(() => xMap(winnerGib, ZOOM_X0, ZOOM_X1, zoomW.value))
const zoomCutoffX = computed(() => xMap(CUTOFF_GIB, ZOOM_X0, ZOOM_X1, zoomW.value))
const zoomRightEdge = computed(() => zoomW.value - pad.right)

const p1536Pair = computed(() => {
  const pair = zoomDowngraded.value.filter((p) => p.effectivePrefill === 1536)
  if (!pair.length) return null
  const avgX = pair.reduce((sum, p) => sum + p.cx, 0) / pair.length
  const minY = Math.min(...pair.map((p) => p.cyP))
  return { x: avgX, y: minY - 12 }
})

const active = ref(null)
const pinnedMetric = ref(null)
const hoverMetric = ref(null)
const focusMetric = computed(() => hoverMetric.value ?? pinnedMetric.value)

const toggleMetric = (m) => {
  pinnedMetric.value = pinnedMetric.value === m ? null : m
  hoverMetric.value = null
}

const statusLabel = (p) => {
  if (p.status === 'winner') return 'chosen safe point (>= 300 MiB free VRAM, matched p2048)'
  if (p.status === 'downgraded') return `excluded from matched curve: silently reduced to p${p.effectivePrefill}`
  if (p.tier === 'coarse') return 'coarse step (matched p2048)'
  return 'fine step (matched p2048)'
}

const readout = computed(() => {
  const p = active.value
  if (!p) return null
  const timing = p.ttftSec ? `${p.ttftSec.toFixed(2)} s TTFT, ${p.wallSec.toFixed(2)} s wall` : `${p.wallSec.toFixed(2)} s wall`
  return {
    head: `${fmtInt.format(p.requestedSlots)} req / ${fmtInt.format(p.actualSlots)} actual slots (${p.gib.toFixed(2)} GiB, p${p.effectivePrefill})`,
    body: `${fmt.format(p.prefill)} prefill and ${fmt.format(p.decode)} decode tok/s, ${timing}, ${fmtInt.format(p.freeVramMib)} MiB free VRAM, ${statusLabel(p)}.`,
  }
})

let observer
onMounted(() => {
  const measure = () => {
    if (fullBox.value) fullW.value = Math.max(280, Math.round(fullBox.value.clientWidth))
    if (zoomBox.value) zoomW.value = Math.max(280, Math.round(zoomBox.value.clientWidth))
  }
  measure()
  observer = new ResizeObserver(measure)
  if (fullBox.value) observer.observe(fullBox.value)
  if (zoomBox.value) observer.observe(zoomBox.value)
})
onBeforeUnmount(() => observer?.disconnect())
</script>

<template>
  <figure class="dc pc pc-sizing" :class="{ 'has-focus': focusMetric != null }">
    <div class="pc-head pc-head-sizing">
      <div class="pc-head-row">
        <EnginePill server="strata" />
        <h3>Unsloth UD-IQ3_S GPU expert cache sizing at fixed 260K (12 matched p2048 points)</h3>
      </div>
      <span class="pc-units">Full 14.45 GiB pinned RAM arena, int8 KV, 260,081 cold tokens, independent left and right axes (overlay, not stacked)</span>
    </div>

    <ul class="dc-legend pc-legend" aria-label="Metric overlay filter">
      <li>
        <button
          type="button"
          class="dc-e-strata"
          :aria-pressed="pinnedMetric === 'prefill'"
          @click="toggleMetric('prefill')"
          @mouseenter="hoverMetric = 'prefill'"
          @mouseleave="hoverMetric = null"
          @focus="hoverMetric = 'prefill'"
          @blur="hoverMetric = null"
        >
          <svg class="dc-line-key" width="24" height="10" viewBox="0 0 24 10" aria-hidden="true">
            <line x1="1" x2="23" y1="5" y2="5" stroke-width="2.4" stroke-linecap="round" />
            <circle class="pc-mk" cx="12" cy="5" r="3.4" />
          </svg>
          <span>Prefill (tok/s, left axis)</span>
        </button>
      </li>
      <li>
        <button
          type="button"
          class="pc-m-decode"
          :aria-pressed="pinnedMetric === 'decode'"
          @click="toggleMetric('decode')"
          @mouseenter="hoverMetric = 'decode'"
          @mouseleave="hoverMetric = null"
          @focus="hoverMetric = 'decode'"
          @blur="hoverMetric = null"
        >
          <svg class="dc-line-key" width="24" height="10" viewBox="0 0 24 10" aria-hidden="true">
            <line x1="1" x2="23" y1="5" y2="5" stroke-width="2.1" stroke-dasharray="6 4" stroke-linecap="round" />
            <path class="pc-mk" :d="diamondPath(12, 5, 4)" />
          </svg>
          <span>Decode (tok/s, right axis)</span>
        </button>
      </li>
    </ul>

    <div class="pc-pair">
      <section class="pc-panel">
        <div class="pc-head">
          <h4>Matched p2048 curve (1.00 to 8.63 GiB)</h4>
          <span class="pc-units">Lines stop at 8.63 GiB; amber zone expands in the zoom panel</span>
        </div>
        <div ref="fullBox" class="dc-plot">
          <svg
            :width="fullW"
            :height="height"
            :viewBox="`0 0 ${fullW} ${height}`"
            role="img"
            aria-label="Dual-axis overlay of Unsloth UD-IQ3_S cold prefill on the left axis (0 to 2,600 tok/s) and decode on the right axis (0 to 130 tok/s) across 12 matched p2048 GPU cache sizes from 1.00 to 8.63 GiB at fixed 260,081 tokens. Prefill stays nearly flat from 1.00 to 2.00 GiB (1,892.5 to 1,898.0 tok/s) while decode rises from 52.5 to 66.8 tok/s. Prefill reaches 2,287.6 tok/s at the 8.50 GiB safe pick (361 MiB free) and peaks at 2,304.2 tok/s at 8.63 GiB (231 MiB free). Four later points past 8.63 GiB silently downgraded prefill chunk size and are excluded from the matched lines."
          >
            <g class="dc-grid">
              <line
                v-for="g in YGRID"
                :key="`fgy-${g.prefill}`"
                :x1="pad.left"
                :x2="fullW - pad.right"
                :y1="yPrefill(g.prefill)"
                :y2="yPrefill(g.prefill)"
              />
              <line
                v-for="t in fullTicks"
                :key="`fgx-${t}`"
                class="pc-grid-v"
                :x1="xMap(t, FULL_X0, FULL_X1, fullW)"
                :x2="xMap(t, FULL_X0, FULL_X1, fullW)"
                :y1="pad.top"
                :y2="baseY"
              />
            </g>

            <rect
              class="pc-zoom-band"
              :x="fullZoomLeft"
              :y="pad.top"
              :width="fullCutoffX - fullZoomLeft"
              :height="baseY - pad.top"
            />
            <rect
              class="pc-downgrade-band"
              :x="fullCutoffX"
              :y="pad.top"
              :width="Math.max(0, fullZoomRight - fullCutoffX)"
              :height="baseY - pad.top"
            />
            <line
              class="pc-downgrade-line"
              :x1="fullCutoffX"
              :x2="fullCutoffX"
              :y1="pad.top"
              :y2="baseY"
            />
            <text
              class="pc-zoom-tag"
              :x="(fullZoomLeft + fullZoomRight) / 2"
              :y="baseY - 7"
              text-anchor="middle"
            >
              zoom
            </text>

            <line
              v-if="active && active.effectivePrefill === 2048"
              class="pc-guide"
              :x1="xMap(active.gib, FULL_X0, FULL_X1, fullW)"
              :x2="xMap(active.gib, FULL_X0, FULL_X1, fullW)"
              :y1="pad.top"
              :y2="baseY"
            />

            <g class="pc-focus-marker">
              <line :x1="fullWinnerX" :x2="fullWinnerX" :y1="pad.top" :y2="baseY" />
            </g>

            <g class="dc-axis">
              <text
                v-for="g in YGRID"
                :key="`fty-p-${g.prefill}`"
                class="pc-axis-prefill"
                :x="pad.left - 8"
                :y="yPrefill(g.prefill) + 4"
                text-anchor="end"
              >
                {{ fmtInt.format(g.prefill) }}
              </text>
              <text
                v-for="g in YGRID"
                :key="`fty-d-${g.decode}`"
                class="pc-axis-decode"
                :x="fullW - pad.right + 8"
                :y="yDecode(g.decode) + 4"
                text-anchor="start"
              >
                {{ g.decode }}
              </text>
              <text
                v-for="(t, i) in fullTicks"
                :key="`ftx-${t}`"
                :x="xMap(t, FULL_X0, FULL_X1, fullW)"
                :y="height - pad.bottom + 17"
                :text-anchor="i === 0 ? 'start' : i === fullTicks.length - 1 ? 'end' : 'middle'"
              >
                {{ t }} GiB
              </text>
              <text class="dc-title pc-axis-prefill" :x="2" :y="pad.top - 10" text-anchor="start">
                {{ fullW < 380 ? 'prefill' : 'prefill tok/s' }}
              </text>
              <text class="dc-title pc-axis-decode" :x="fullW - 2" :y="pad.top - 10" text-anchor="end">
                {{ fullW < 380 ? 'decode' : 'decode tok/s' }}
              </text>
              <text class="dc-title" :x="fullW - pad.right" :y="height - 2" text-anchor="end">actual GPU expert cache</text>
            </g>

            <g
              class="dc-series pc-series pc-m-decode"
              :class="{ 'is-focus': focusMetric === 'decode' }"
            >
              <polyline :points="fullDecodeLine" stroke-dasharray="6 4" />
              <g
                v-for="p in fullPlotted"
                :key="`fd-${p.cell}`"
                class="pc-pt"
                :class="{
                  'is-winner': p.status === 'winner',
                  'is-active': active?.cell === p.cell,
                }"
                tabindex="0"
                role="button"
                :aria-label="`Decode matched p2048: ${p.gib.toFixed(2)} GiB cache, ${fmt.format(p.decode)} tok/s decode, ${fmt.format(p.prefill)} tok/s prefill, ${fmtInt.format(p.freeVramMib)} MiB free VRAM`"
                @mouseenter="active = p"
                @mouseleave="active = null"
                @focus="active = p"
                @blur="active = null"
              >
                <circle class="pc-hit" :cx="p.cx" :cy="p.cyD" r="8" />
                <circle v-if="p.status === 'winner' || active?.cell === p.cell" class="pc-winner-ring" :cx="p.cx" :cy="p.cyD" r="6.2" />
                <path class="pc-mk-shape" :d="diamondPath(p.cx, p.cyD, p.tier === 'coarse' ? 4.0 : 3.2)" />
                <title>Decode: {{ p.gib.toFixed(2) }} GiB, {{ fmt.format(p.decode) }} tok/s, {{ fmtInt.format(p.freeVramMib) }} MiB free</title>
              </g>
            </g>

            <g
              class="dc-series pc-series dc-e-strata is-primary"
              :class="{ 'is-focus': focusMetric === 'prefill' }"
            >
              <polyline :points="fullPrefillLine" />
              <g
                v-for="p in fullPlotted"
                :key="`fp-${p.cell}`"
                class="pc-pt"
                :class="{
                  'is-winner': p.status === 'winner',
                  'is-active': active?.cell === p.cell,
                }"
                tabindex="0"
                role="button"
                :aria-label="`Prefill matched p2048: ${p.gib.toFixed(2)} GiB cache, ${fmt.format(p.prefill)} tok/s prefill, ${fmt.format(p.decode)} tok/s decode, ${fmtInt.format(p.freeVramMib)} MiB free VRAM`"
                @mouseenter="active = p"
                @mouseleave="active = null"
                @focus="active = p"
                @blur="active = null"
              >
                <circle class="pc-hit" :cx="p.cx" :cy="p.cyP" r="8" />
                <circle v-if="p.status === 'winner' || active?.cell === p.cell" class="pc-winner-ring" :cx="p.cx" :cy="p.cyP" r="6.5" />
                <circle class="pc-dot" :cx="p.cx" :cy="p.cyP" :r="p.tier === 'coarse' ? 3.5 : 2.7" />
                <title>Prefill: {{ p.gib.toFixed(2) }} GiB, {{ fmt.format(p.prefill) }} tok/s, {{ fmtInt.format(p.freeVramMib) }} MiB free</title>
              </g>
            </g>
          </svg>
        </div>
        <p class="pc-peek">
          <strong>1 to 2 GiB</strong>: prefill flat (<strong>1,892.5</strong> to <strong>1,898.0</strong>), decode up 27% (<strong>52.5</strong> to <strong>66.8</strong>). Safe pick: <strong>8.50 GiB</strong> (<strong>2,287.6 / 87.8</strong>, <strong>361 MiB</strong> free).
        </p>
      </section>

      <section class="pc-panel">
        <div class="pc-head">
          <h4>Upper edge and silent chunk downgrade (8.25 to 9.01 GiB)</h4>
          <span class="pc-units">Matched p2048 ends at 8.63 GiB; hollow amber marks are excluded downgrades</span>
        </div>
        <div ref="zoomBox" class="dc-plot">
          <svg
            :width="zoomW"
            :height="height"
            :viewBox="`0 0 ${zoomW} ${height}`"
            role="img"
            aria-label="Upper-edge zoom from 8.25 to 9.01 GiB at fixed 260,081 tokens. Matched p2048 prefill reaches 2,287.6 tok/s at the 8.50 GiB safe pick (361 MiB free) and peaks at 2,304.2 tok/s at 8.63 GiB (231 MiB free), where the matched lines end. Past 8.63 GiB, four excluded points silently reduced prefill chunk size to p1536 (8.72 and 8.76 GiB), p1024 (8.89 GiB), and p512 (9.01 GiB); they appear as unconnected hollow amber markers."
          >
            <g class="dc-grid">
              <line
                v-for="g in YGRID"
                :key="`zgy-${g.prefill}`"
                :x1="pad.left"
                :x2="zoomW - pad.right"
                :y1="yPrefill(g.prefill)"
                :y2="yPrefill(g.prefill)"
              />
              <line
                v-for="t in zoomTicks"
                :key="`zgx-${t}`"
                class="pc-grid-v"
                :x1="xMap(t, ZOOM_X0, ZOOM_X1, zoomW)"
                :x2="xMap(t, ZOOM_X0, ZOOM_X1, zoomW)"
                :y1="pad.top"
                :y2="baseY"
              />
            </g>

            <g class="pc-downgrade-zone">
              <rect
                class="pc-downgrade-band"
                :x="zoomCutoffX"
                :y="pad.top"
                :width="Math.max(0, zoomRightEdge - zoomCutoffX)"
                :height="baseY - pad.top"
              />
              <line
                class="pc-downgrade-line"
                :x1="zoomCutoffX"
                :x2="zoomCutoffX"
                :y1="pad.top"
                :y2="baseY"
              />
              <text
                class="pc-downgrade-head"
                :x="zoomCutoffX + 5"
                :y="pad.top - 10"
                text-anchor="start"
              >
                {{ zoomW < 400 ? 'excluded' : 'silent downgrade (excluded)' }}
              </text>
            </g>

            <line
              v-if="active && active.tier === 'fine'"
              class="pc-guide"
              :x1="xMap(active.gib, ZOOM_X0, ZOOM_X1, zoomW)"
              :x2="xMap(active.gib, ZOOM_X0, ZOOM_X1, zoomW)"
              :y1="pad.top"
              :y2="baseY"
            />

            <g class="pc-focus-marker">
              <line :x1="zoomWinnerX" :x2="zoomWinnerX" :y1="pad.top" :y2="baseY" />
              <text :x="zoomWinnerX" :y="pad.top - 10" text-anchor="middle">
                {{ zoomW < 420 ? '8.50 GiB' : 'safe: 8.50 GiB' }}
              </text>
            </g>

            <g class="dc-axis">
              <text
                v-for="g in YGRID"
                :key="`zty-p-${g.prefill}`"
                class="pc-axis-prefill"
                :x="pad.left - 8"
                :y="yPrefill(g.prefill) + 4"
                text-anchor="end"
              >
                {{ fmtInt.format(g.prefill) }}
              </text>
              <text
                v-for="g in YGRID"
                :key="`zty-d-${g.decode}`"
                class="pc-axis-decode"
                :x="zoomW - pad.right + 8"
                :y="yDecode(g.decode) + 4"
                text-anchor="start"
              >
                {{ g.decode }}
              </text>
              <text
                v-for="(t, i) in zoomTicks"
                :key="`ztx-${t}`"
                :x="xMap(t, ZOOM_X0, ZOOM_X1, zoomW)"
                :y="height - pad.bottom + 17"
                :text-anchor="i === 0 ? 'start' : i === zoomTicks.length - 1 ? 'end' : 'middle'"
              >
                {{ t.toFixed(2) }} GiB
              </text>
              <text class="dc-title pc-axis-prefill" :x="2" :y="pad.top - 10" text-anchor="start">
                {{ zoomW < 380 ? 'prefill' : 'prefill tok/s' }}
              </text>
              <text class="dc-title pc-axis-decode" :x="zoomW - 2" :y="pad.top - 10" text-anchor="end">
                {{ zoomW < 380 ? 'decode' : 'decode tok/s' }}
              </text>
              <text class="dc-title" :x="zoomW - pad.right" :y="height - 2" text-anchor="end">actual GPU expert cache</text>
            </g>

            <g
              class="dc-series pc-series pc-m-decode"
              :class="{ 'is-focus': focusMetric === 'decode' }"
            >
              <polyline :points="zoomDecodeLine" stroke-dasharray="6 4" />
              <g
                v-for="p in zoomPlotted"
                :key="`zd-${p.cell}`"
                class="pc-pt"
                :class="{
                  'is-winner': p.status === 'winner',
                  'is-active': active?.cell === p.cell,
                }"
                tabindex="0"
                role="button"
                :aria-label="`Decode matched p2048: ${p.gib.toFixed(2)} GiB cache, ${fmt.format(p.decode)} tok/s decode, ${fmt.format(p.prefill)} tok/s prefill, ${p.freeVramMib} MiB free VRAM`"
                @mouseenter="active = p"
                @mouseleave="active = null"
                @focus="active = p"
                @blur="active = null"
              >
                <circle class="pc-hit" :cx="p.cx" :cy="p.cyD" r="10" />
                <circle v-if="p.status === 'winner' || active?.cell === p.cell" class="pc-winner-ring" :cx="p.cx" :cy="p.cyD" r="7" />
                <path class="pc-mk-shape" :d="diamondPath(p.cx, p.cyD, p.status === 'winner' ? 4.8 : 4.2)" />
                <title>Decode matched p2048: {{ p.gib.toFixed(2) }} GiB, {{ fmt.format(p.decode) }} tok/s, {{ p.freeVramMib }} MiB free</title>
              </g>
              <g
                v-for="p in zoomDowngraded"
                :key="`zdd-${p.cell}`"
                class="pc-pt is-rejected"
                :class="{ 'is-active': active?.cell === p.cell }"
                tabindex="0"
                role="button"
                :aria-label="`Excluded decode (silently reduced to p${p.effectivePrefill}): ${p.gib.toFixed(2)} GiB cache, ${fmt.format(p.decode)} tok/s decode, ${fmt.format(p.prefill)} tok/s prefill, ${p.freeVramMib} MiB free VRAM`"
                @mouseenter="active = p"
                @mouseleave="active = null"
                @focus="active = p"
                @blur="active = null"
              >
                <circle class="pc-hit" :cx="p.cx" :cy="p.cyD" r="9" />
                <path class="pc-mk-shape" :d="diamondPath(p.cx, p.cyD, 3.8)" />
                <title>Excluded (p{{ p.effectivePrefill }}): {{ p.gib.toFixed(2) }} GiB, {{ fmt.format(p.decode) }} tok/s decode</title>
              </g>
            </g>

            <g
              class="dc-series pc-series dc-e-strata is-primary"
              :class="{ 'is-focus': focusMetric === 'prefill' }"
            >
              <polyline :points="zoomPrefillLine" />
              <g
                v-for="p in zoomPlotted"
                :key="`zp-${p.cell}`"
                class="pc-pt"
                :class="{
                  'is-winner': p.status === 'winner',
                  'is-active': active?.cell === p.cell,
                }"
                tabindex="0"
                role="button"
                :aria-label="`Prefill matched p2048: ${p.gib.toFixed(2)} GiB cache, ${fmt.format(p.prefill)} tok/s prefill, ${fmt.format(p.decode)} tok/s decode, ${p.freeVramMib} MiB free VRAM`"
                @mouseenter="active = p"
                @mouseleave="active = null"
                @focus="active = p"
                @blur="active = null"
              >
                <circle class="pc-hit" :cx="p.cx" :cy="p.cyP" r="10" />
                <circle v-if="p.status === 'winner' || active?.cell === p.cell" class="pc-winner-ring" :cx="p.cx" :cy="p.cyP" r="7.5" />
                <circle class="pc-dot" :cx="p.cx" :cy="p.cyP" :r="p.status === 'winner' ? 4.4 : 3.8" />
                <title>Prefill matched p2048: {{ p.gib.toFixed(2) }} GiB, {{ fmt.format(p.prefill) }} tok/s, {{ p.freeVramMib }} MiB free</title>
              </g>
              <g
                v-for="p in zoomDowngraded"
                :key="`zdp-${p.cell}`"
                class="pc-pt is-rejected"
                :class="{ 'is-active': active?.cell === p.cell }"
                tabindex="0"
                role="button"
                :aria-label="`Excluded prefill (silently reduced to p${p.effectivePrefill}): ${p.gib.toFixed(2)} GiB cache, ${fmt.format(p.prefill)} tok/s prefill, ${fmt.format(p.decode)} tok/s decode, ${p.freeVramMib} MiB free VRAM`"
                @mouseenter="active = p"
                @mouseleave="active = null"
                @focus="active = p"
                @blur="active = null"
              >
                <circle class="pc-hit" :cx="p.cx" :cy="p.cyP" r="9" />
                <circle class="pc-dot" :cx="p.cx" :cy="p.cyP" r="3.9" />
                <title>Excluded (silently reduced to p{{ p.effectivePrefill }}): {{ p.gib.toFixed(2) }} GiB, {{ fmt.format(p.prefill) }} tok/s prefill</title>
              </g>
            </g>

            <g class="pc-chunk-tags" aria-hidden="true">
              <text
                v-if="p1536Pair"
                :x="p1536Pair.x"
                :y="p1536Pair.y"
                text-anchor="middle"
              >
                p1536
              </text>
              <template v-for="p in zoomDowngraded" :key="`tag-${p.cell}`">
                <text
                  v-if="p.effectivePrefill !== 1536"
                  :x="p.cx"
                  :y="p.cyP + 18"
                  text-anchor="middle"
                >
                  p{{ p.effectivePrefill }}
                </text>
              </template>
            </g>
          </svg>
        </div>
        <p class="pc-peek">
          Matched p2048 peaks at <strong>2,304.2</strong> (<strong>8.63 GiB</strong>, 231 MiB free). Four excluded cells (<strong>8.72</strong> to <strong>9.01 GiB</strong>) silently dropped to <strong>p1536</strong>, <strong>p1536</strong>, <strong>p1024</strong>, and <strong>p512</strong>.
        </p>
      </section>
    </div>

    <p class="dc-readout" aria-live="polite">
      <template v-if="readout"><b>{{ readout.head }}.</b> {{ readout.body }}</template>
      <template v-else>Hover or tab to any point to read prefill, decode, VRAM headroom, and effective chunk size, or click a metric above to isolate it.</template>
    </p>
    <figcaption class="dc-key">
      12 matched p2048 points (1.00 to 8.63 GiB) form the plotted curves. Four later cells (8.72 to 9.01 GiB) silently reduced prefill chunks to p1536, p1536, p1024, and p512 at pre-allocation and appear only as unconnected hollow amber markers in the zoom panel. Also excluded: 0 GiB (verifier-blocked before warmup), 9.14 GiB (p1024 retry, 17 MiB free), and 9.27 GiB (boot allocation failed).
    </figcaption>
  </figure>
</template>

<style scoped>
.pc-downgrade-band {
  fill: var(--ink-amber-soft);
}

.pc-downgrade-line {
  stroke: var(--ink-amber);
  stroke-width: 1.3;
  stroke-dasharray: 4 3;
}

.pc-downgrade-head {
  font-size: 10.5px;
  font-weight: 600;
  fill: var(--ink-amber);
}

.pc-chunk-tags text {
  font-family: var(--vp-font-family-mono);
  font-size: 10px;
  font-weight: 600;
  fill: var(--ink-amber);
}
</style>
