<script setup>
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import data from '../data/qwen4-ista-coding.json'
import EnginePill from './EnginePill.vue'

const FULL_X0 = 0.78
const FULL_X1 = 6.26
const ZOOM_X0 = 5.66
const ZOOM_X1 = 6.16
const STOP_BOUNDARY_GIB = 6.057
const YMAX_PREFILL = 2100
const YMAX_DECODE = 140
const YGRID = [
  { prefill: 0, decode: 0 },
  { prefill: 600, decode: 40 },
  { prefill: 1200, decode: 80 },
  { prefill: 1800, decode: 120 },
]
const FULL_XTICKS = [1, 2, 3, 4, 5, 6]

const fmt = new Intl.NumberFormat('en', { maximumFractionDigits: 1 })
const fmtInt = new Intl.NumberFormat('en')

const diamondPath = (x, y, r = 4.2) => {
  const f = (n) => n.toFixed(1)
  return `M${f(x)} ${f(y - r)}L${f(x + r)} ${f(y)}L${f(x)} ${f(y + r)}L${f(x - r)} ${f(y)}z`
}

const sizing = data.sizing
const selection = sizing.selection
const safetyStop = sizing.safetyStop
const points = sizing.matched
const upperPoints = points.filter((p) => p.actualGib >= 5.7)

const fullBox = ref(null)
const zoomBox = ref(null)
const fullW = ref(460)
const zoomW = ref(460)
const height = 264
const pad = { top: 34, right: 44, bottom: 48, left: 48 }

const xMap = (gib, x0, x1, w) => pad.left + ((gib - x0) / (x1 - x0)) * (w - pad.left - pad.right)
const yPrefill = (v) => pad.top + (height - pad.top - pad.bottom) - (v / YMAX_PREFILL) * (height - pad.top - pad.bottom)
const yDecode = (v) => pad.top + (height - pad.top - pad.bottom) - (v / YMAX_DECODE) * (height - pad.top - pad.bottom)
const baseY = yPrefill(0)
const prefillFloorY = yPrefill(selection.prefill90Floor)
const decodeFloorY = yDecode(selection.decode90Floor)

const fullPlotted = computed(() =>
  points.map((p) => ({
    ...p,
    cx: xMap(p.actualGib, FULL_X0, FULL_X1, fullW.value),
    reqX: p.requestedTargetGib != null ? xMap(p.requestedTargetGib, FULL_X0, FULL_X1, fullW.value) : null,
    cyP: yPrefill(p.prefill),
    cyD: yDecode(p.decode),
  })),
)
const fullCoarseSpans = computed(() => fullPlotted.value.filter((p) => p.reqX != null))
const fullPrefillLine = computed(() => fullPlotted.value.map((p) => `${p.cx.toFixed(1)},${p.cyP.toFixed(1)}`).join(' '))
const fullDecodeLine = computed(() => fullPlotted.value.map((p) => `${p.cx.toFixed(1)},${p.cyD.toFixed(1)}`).join(' '))
const fullZoomLeft = computed(() => xMap(ZOOM_X0, FULL_X0, FULL_X1, fullW.value))
const fullZoomRight = computed(() => xMap(ZOOM_X1, FULL_X0, FULL_X1, fullW.value))
const fullSelectedX = computed(() => xMap(selection.selectedActualGib, FULL_X0, FULL_X1, fullW.value))
const fullFloorLabelX = computed(() => xMap(4.55, FULL_X0, FULL_X1, fullW.value))

const zoomPlotted = computed(() =>
  upperPoints.map((p) => ({
    ...p,
    cx: xMap(p.actualGib, ZOOM_X0, ZOOM_X1, zoomW.value),
    cyP: yPrefill(p.prefill),
    cyD: yDecode(p.decode),
  })),
)
const zoomPrefillLine = computed(() => zoomPlotted.value.map((p) => `${p.cx.toFixed(1)},${p.cyP.toFixed(1)}`).join(' '))
const zoomDecodeLine = computed(() => zoomPlotted.value.map((p) => `${p.cx.toFixed(1)},${p.cyD.toFixed(1)}`).join(' '))
const zoomStopX = computed(() => xMap(STOP_BOUNDARY_GIB, ZOOM_X0, ZOOM_X1, zoomW.value))
const zoomRightEdge = computed(() => zoomW.value - pad.right)

const active = ref(null)
const pinnedMetric = ref(null)
const hoverMetric = ref(null)
const focusMetric = computed(() => hoverMetric.value ?? pinnedMetric.value)

const toggleMetric = (m) => {
  pinnedMetric.value = pinnedMetric.value === m ? null : m
  hoverMetric.value = null
}

const policyLabel = (p) =>
  p.midCoverageOverride
    ? 'mid-coverage adaptive defaults (every 2, 192 swaps, decay 0.92)'
    : 'baseline adaptive defaults (no mid-coverage override logged)'

const statusLabel = (p) => {
  if (p.status === 'selected') return 'selected cache (>= 90% of both safe peaks, >= 300 MiB free VRAM)'
  if (p.tier === 'coarse') return 'coarse step (matched p2048)'
  return 'upper-edge fine step (matched p2048)'
}

const pointAria = (metric, p) => {
  const reqPart =
    p.requestedTargetGib != null
      ? `${p.requestedTargetGib} GiB target (${fmtInt.format(p.requestedSlots)} requested slots)`
      : `${fmtInt.format(p.requestedSlots)} requested slots`
  return `${metric}: ${reqPart}, ${p.actualGib.toFixed(3)} GiB actual (${fmtInt.format(p.actualSlots)} actual slots), ${fmt.format(p.prefill)} tok/s prefill, ${fmt.format(p.decode)} tok/s decode, ${fmtInt.format(p.minFreeVramMib)} MiB free VRAM, ${policyLabel(p)}`
}

const readout = computed(() => {
  const p = active.value
  if (!p) return null
  const reqText =
    p.requestedTargetGib != null
      ? `${p.requestedTargetGib} GiB target (${fmtInt.format(p.requestedSlots)} req slots) allocated ${p.actualGib.toFixed(3)} GiB actual (${fmtInt.format(p.actualSlots)} slots)`
      : `${fmtInt.format(p.requestedSlots)} req slots allocated ${p.actualGib.toFixed(3)} GiB actual (${fmtInt.format(p.actualSlots)} slots)`
  const pPct = ((p.prefill / selection.safePrefillPeak) * 100).toFixed(1)
  const dPct = ((p.decode / selection.safeDecodePeak) * 100).toFixed(1)
  return {
    head: reqText,
    body: `${fmt.format(p.prefill)} prefill (${pPct}% peak), ${fmt.format(p.decode)} decode (${dPct}% peak) tok/s, ${p.ttftSec.toFixed(2)} s TTFT, ${fmtInt.format(p.minFreeVramMib)} MiB free VRAM, 0.0 MiB scope swap, ${policyLabel(p)}, ${statusLabel(p)}.`,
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
        <h3>ISTA IQ3_XXS-GSQ-RCO GPU expert cache sizing at fixed 260K (8 matched p2048 points)</h3>
      </div>
      <span class="pc-units">
        Full 11.28 GiB pinned RAM arena, native FP16 KV, BF16 n-gram, xhigh effort, independent left and right axes (overlay, not stacked)
      </span>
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
          <h4>Full measured range (1.144 to 6.011 GiB actual)</h4>
          <span class="pc-units">Bottom ticks connect coarse 1 to 5 GiB targets to actual allocated GiB</span>
        </div>
        <div ref="fullBox" class="dc-plot">
          <svg
            :width="fullW"
            :height="height"
            :viewBox="`0 0 ${fullW} ${height}`"
            role="img"
            aria-label="Dual-axis overlay of Strata FP16 KV cold prefill on the left axis (0 to 2,100 tok/s) and decode on the right axis (0 to 140 tok/s) across 8 matched p2048 GPU cache sizes from 1.144 to 6.011 GiB actual at fixed 260,082 tokens. Coarse targets of 1 to 5 GiB allocated 1.144, 2.287, 3.430, 4.572, and 5.716 GiB actual; exact 3.0 GiB was not tested. The 3.430 GiB cell is selected as the smallest point clearing both 90% safe-peak floors (1,722.1 prefill and 85.3 decode tok/s), reaching 1,809.2 prefill and 91.5 decode tok/s with 2,989 MiB free VRAM. No cliff occurred up to 6.011 GiB (347 MiB free)."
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
                v-for="t in FULL_XTICKS"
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
              :width="fullZoomRight - fullZoomLeft"
              :height="baseY - pad.top"
            />
            <text
              class="pc-zoom-tag"
              :x="(fullZoomLeft + fullZoomRight) / 2"
              :y="baseY - 20"
              text-anchor="middle"
              :style="fullW < 380 ? 'font-size: 9px' : undefined"
            >
              zoom
            </text>

            <g class="pc-floor-group">
              <line
                class="pc-floor-line pc-floor-prefill"
                :x1="pad.left"
                :x2="fullW - pad.right"
                :y1="prefillFloorY"
                :y2="prefillFloorY"
              />
              <text
                class="pc-floor-text pc-floor-prefill"
                :x="fullFloorLabelX"
                :y="prefillFloorY + 12"
                text-anchor="middle"
              >
                {{ fullW < 410 ? '90% prefill' : '90% prefill (1,722.1)' }}
              </text>
              <line
                class="pc-floor-line pc-floor-decode"
                :x1="pad.left"
                :x2="fullW - pad.right"
                :y1="decodeFloorY"
                :y2="decodeFloorY"
              />
              <text
                class="pc-floor-text pc-floor-decode"
                :x="fullFloorLabelX"
                :y="decodeFloorY + 13"
                text-anchor="middle"
              >
                {{ fullW < 410 ? '90% decode' : '90% decode (85.3)' }}
              </text>
            </g>

            <g class="pc-req-offsets" aria-hidden="true">
              <g
                v-for="p in fullCoarseSpans"
                :key="`req-${p.cell}`"
                class="pc-req-pair"
                :class="{ 'is-selected': p.status === 'selected', 'is-active': active?.cell === p.cell }"
              >
                <line :x1="p.reqX" :x2="p.cx" :y1="baseY - 6" :y2="baseY - 6" />
                <circle class="pc-req-dot" :cx="p.reqX" :cy="baseY - 6" r="2.2" />
                <circle class="pc-act-dot" :cx="p.cx" :cy="baseY - 6" r="2.2" />
              </g>
            </g>

            <line
              v-if="active && active.requestedTargetGib != null"
              class="pc-req-guide"
              :x1="xMap(active.requestedTargetGib, FULL_X0, FULL_X1, fullW)"
              :x2="xMap(active.requestedTargetGib, FULL_X0, FULL_X1, fullW)"
              :y1="pad.top"
              :y2="baseY"
            />

            <line
              v-if="active"
              class="pc-guide"
              :x1="xMap(active.actualGib, FULL_X0, FULL_X1, fullW)"
              :x2="xMap(active.actualGib, FULL_X0, FULL_X1, fullW)"
              :y1="pad.top"
              :y2="baseY"
            />

            <g class="pc-focus-marker">
              <line :x1="fullSelectedX" :x2="fullSelectedX" :y1="pad.top" :y2="baseY" />
              <text :x="fullSelectedX" :y="pad.top - 10" text-anchor="middle">
                {{ fullW < 400 ? '3.43 GiB' : 'selected: 3.430 GiB' }}
              </text>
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
                v-for="(t, i) in FULL_XTICKS"
                :key="`ftx-${t}`"
                :x="xMap(t, FULL_X0, FULL_X1, fullW)"
                :y="baseY + 17"
                :text-anchor="i === 0 ? 'start' : i === FULL_XTICKS.length - 1 ? 'end' : 'middle'"
              >
                {{ fullW < 380 ? `${t}` : `${t} GiB` }}
              </text>
              <text class="dc-title pc-axis-prefill" :x="2" :y="pad.top - 10" text-anchor="start">
                {{ fullW < 380 ? 'prefill' : 'prefill tok/s' }}
              </text>
              <text class="dc-title pc-axis-decode" :x="fullW - 2" :y="pad.top - 10" text-anchor="end">
                {{ fullW < 380 ? 'decode' : 'decode tok/s' }}
              </text>
              <text class="dc-title" :x="fullW - pad.right" :y="height - 4" text-anchor="end">
                actual GPU expert cache (GiB)
              </text>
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
                  'is-winner': p.status === 'selected',
                  'is-active': active?.cell === p.cell,
                }"
                tabindex="0"
                role="button"
                :aria-label="pointAria('Decode', p)"
                @mouseenter="active = p"
                @mouseleave="active = null"
                @focus="active = p"
                @blur="active = null"
              >
                <circle class="pc-hit" :cx="p.cx" :cy="p.cyD" r="8" />
                <circle v-if="p.status === 'selected' || active?.cell === p.cell" class="pc-winner-ring" :cx="p.cx" :cy="p.cyD" r="6.4" />
                <path class="pc-mk-shape" :d="diamondPath(p.cx, p.cyD, p.status === 'selected' ? 4.6 : p.tier === 'coarse' ? 4.0 : 3.2)" />
                <title>Decode: {{ p.actualGib.toFixed(3) }} GiB actual ({{ fmt.format(p.decode) }} tok/s, {{ fmtInt.format(p.minFreeVramMib) }} MiB free)</title>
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
                  'is-winner': p.status === 'selected',
                  'is-active': active?.cell === p.cell,
                }"
                tabindex="0"
                role="button"
                :aria-label="pointAria('Prefill', p)"
                @mouseenter="active = p"
                @mouseleave="active = null"
                @focus="active = p"
                @blur="active = null"
              >
                <circle class="pc-hit" :cx="p.cx" :cy="p.cyP" r="8" />
                <circle v-if="p.status === 'selected' || active?.cell === p.cell" class="pc-winner-ring" :cx="p.cx" :cy="p.cyP" r="6.8" />
                <circle class="pc-dot" :cx="p.cx" :cy="p.cyP" :r="p.status === 'selected' ? 4.2 : p.tier === 'coarse' ? 3.5 : 2.8" />
                <title>Prefill: {{ p.actualGib.toFixed(3) }} GiB actual ({{ fmt.format(p.prefill) }} tok/s, {{ fmtInt.format(p.minFreeVramMib) }} MiB free)</title>
              </g>
            </g>
          </svg>
        </div>
        <p class="pc-peek">
          Selected <strong>3.430 GiB</strong> actual (3 GiB target): <strong>1,809.2</strong> prefill, <strong>91.5</strong> decode tok/s, <strong>2,989 MiB</strong> free. Exact 3.0 GiB was not tested.
        </p>
      </section>

      <section class="pc-panel">
        <div class="pc-head">
          <h4>Upper-edge zoom (5.716 to 6.011 GiB actual)</h4>
          <span class="pc-units">No cliff observed; probing stopped before the 300 MiB VRAM floor</span>
        </div>
        <div ref="zoomBox" class="dc-plot">
          <svg
            :width="zoomW"
            :height="height"
            :viewBox="`0 0 ${zoomW} ${height}`"
            role="img"
            aria-label="Upper-edge zoom from 5.716 to 6.011 GiB actual cache at fixed 260,082 tokens on the same zero-based prefill and decode axes. Prefill edges from 1,902.3 to 1,913.4 tok/s and decode stays between 93.1 and 94.8 tok/s as free VRAM drops from 649 to 347 MiB. An amber safety-stop region marks the 300 MiB headroom floor before the unrun 6.107 GiB step (projected 248.8 MiB free)."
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
                v-for="p in zoomPlotted"
                :key="`zgx-${p.cell}`"
                class="pc-grid-v"
                :x1="p.cx"
                :x2="p.cx"
                :y1="pad.top"
                :y2="baseY"
              />
            </g>

            <g class="pc-stop-region">
              <rect
                class="pc-stop-band"
                :x="zoomStopX"
                :y="pad.top"
                :width="Math.max(0, zoomRightEdge - zoomStopX)"
                :height="baseY - pad.top"
              />
              <line
                class="pc-stop-line"
                :x1="zoomStopX"
                :x2="zoomStopX"
                :y1="pad.top"
                :y2="baseY"
              />
              <text
                class="pc-stop-head"
                :x="zoomStopX - 4"
                :y="pad.top - 10"
                text-anchor="end"
              >
                {{ zoomW < 390 ? '300 MiB stop' : '300 MiB free stop' }}
              </text>
              <text
                class="pc-stop-note"
                :x="(zoomStopX + zoomRightEdge) / 2"
                :y="baseY - 26"
                text-anchor="middle"
              >
                not
              </text>
              <text
                class="pc-stop-note"
                :x="(zoomStopX + zoomRightEdge) / 2"
                :y="baseY - 13"
                text-anchor="middle"
              >
                run
              </text>
            </g>

            <line
              v-if="active && active.actualGib >= 5.7"
              class="pc-guide"
              :x1="xMap(active.actualGib, ZOOM_X0, ZOOM_X1, zoomW)"
              :x2="xMap(active.actualGib, ZOOM_X0, ZOOM_X1, zoomW)"
              :y1="pad.top"
              :y2="baseY"
            />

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
              <template v-for="p in zoomPlotted" :key="`ztx-${p.cell}`">
                <text :x="p.cx" :y="baseY + 16" text-anchor="middle">
                  {{ p.actualGib.toFixed(2) }}
                </text>
                <text class="pc-vram-sub" :x="p.cx" :y="baseY + 30" text-anchor="middle">
                  {{ zoomW < 400 ? `${p.minFreeVramMib}M` : `${p.minFreeVramMib} MiB` }}
                </text>
              </template>
              <text class="dc-title pc-axis-prefill" :x="2" :y="pad.top - 10" text-anchor="start">
                {{ zoomW < 380 ? 'prefill' : 'prefill tok/s' }}
              </text>
              <text class="dc-title pc-axis-decode" :x="zoomW - 2" :y="pad.top - 10" text-anchor="end">
                {{ zoomW < 380 ? 'decode' : 'decode tok/s' }}
              </text>
              <text class="dc-title" :x="zoomW - pad.right" :y="height - 4" text-anchor="end">
                actual GiB / min free VRAM
              </text>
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
                :class="{ 'is-active': active?.cell === p.cell }"
                tabindex="0"
                role="button"
                :aria-label="pointAria('Decode', p)"
                @mouseenter="active = p"
                @mouseleave="active = null"
                @focus="active = p"
                @blur="active = null"
              >
                <circle class="pc-hit" :cx="p.cx" :cy="p.cyD" r="10" />
                <circle v-if="active?.cell === p.cell" class="pc-winner-ring" :cx="p.cx" :cy="p.cyD" r="7" />
                <path class="pc-mk-shape" :d="diamondPath(p.cx, p.cyD, 4.2)" />
                <title>Decode: {{ p.actualGib.toFixed(3) }} GiB actual ({{ fmt.format(p.decode) }} tok/s, {{ p.minFreeVramMib }} MiB free)</title>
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
                :class="{ 'is-active': active?.cell === p.cell }"
                tabindex="0"
                role="button"
                :aria-label="pointAria('Prefill', p)"
                @mouseenter="active = p"
                @mouseleave="active = null"
                @focus="active = p"
                @blur="active = null"
              >
                <circle class="pc-hit" :cx="p.cx" :cy="p.cyP" r="10" />
                <circle v-if="active?.cell === p.cell" class="pc-winner-ring" :cx="p.cx" :cy="p.cyP" r="7.4" />
                <circle class="pc-dot" :cx="p.cx" :cy="p.cyP" r="3.8" />
                <title>Prefill: {{ p.actualGib.toFixed(3) }} GiB actual ({{ fmt.format(p.prefill) }} tok/s, {{ p.minFreeVramMib }} MiB free)</title>
              </g>
            </g>
          </svg>
        </div>
        <p class="pc-peek">
          Safe peaks: <strong>1,913.4</strong> prefill (<strong>6.011 GiB</strong>, <strong>347 MiB</strong> free), <strong>94.8</strong> decode (<strong>5.913 GiB</strong>). Next step (~<strong>6.107 GiB</strong>, est. <strong>248.8 MiB</strong> free) stopped before 300 MiB floor.
        </p>
      </section>
    </div>

    <p class="dc-readout" aria-live="polite">
      <template v-if="readout"><b>{{ readout.head }}.</b> {{ readout.body }}</template>
      <template v-else>Hover or tab to any point to read requested versus actual slots, prefill and decode tok/s, free VRAM, and logged adaptation defaults, or click a metric above to isolate it.</template>
    </p>
    <figcaption class="dc-key">
      All 8 matched p2048 points are plotted at actual allocated GiB on zero-based dual axes (260,082 cold tokens, zero prefill downgrades, zero OOM trials). Baseline ticks link coarse 1 to 5 GiB targets to actual ~1.14 GiB steps. Mid-coverage adaptive defaults logged from 2.287 GiB up, not at 1.144 GiB.
    </figcaption>
  </figure>
</template>

<style scoped>
.pc-floor-line {
  fill: none;
  stroke-width: 1.1;
  stroke-dasharray: 3 4;
  opacity: 0.6;
}

.pc-floor-prefill {
  stroke: var(--e-strata);
  fill: var(--e-strata);
}

.pc-floor-decode {
  stroke: var(--vp-c-brand-1);
  fill: var(--vp-c-brand-1);
}

.pc-floor-text {
  stroke: none;
  font-size: 10.5px;
  font-weight: 500;
  opacity: 0.9;
}

.pc-req-pair line {
  stroke: var(--vp-c-text-3);
  stroke-width: 1.25;
  opacity: 0.55;
}

.pc-req-dot {
  fill: var(--vp-c-bg);
  stroke: var(--vp-c-text-3);
  stroke-width: 1.2;
}

.pc-act-dot {
  fill: var(--vp-c-text-3);
  stroke: none;
}

.pc-req-pair.is-selected line,
.pc-req-pair.is-active line {
  stroke: var(--vp-c-brand-1);
  stroke-width: 1.6;
  opacity: 0.95;
}

.pc-req-pair.is-selected .pc-req-dot,
.pc-req-pair.is-active .pc-req-dot {
  stroke: var(--vp-c-brand-1);
}

.pc-req-pair.is-selected .pc-act-dot,
.pc-req-pair.is-active .pc-act-dot {
  fill: var(--vp-c-brand-1);
}

.pc-req-guide {
  stroke: var(--vp-c-text-3);
  stroke-width: 1;
  stroke-dasharray: 2 4;
  opacity: 0.5;
}

.pc-stop-band {
  fill: var(--ink-amber-soft);
}

.pc-stop-line {
  stroke: var(--ink-amber);
  stroke-width: 1.4;
  stroke-dasharray: 4 3;
}

.pc-stop-head {
  font-size: 11px;
  font-weight: 600;
  fill: var(--ink-amber);
}

.pc-stop-note {
  font-size: 10.5px;
  font-weight: 600;
  fill: var(--ink-amber);
}
</style>
