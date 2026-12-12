<script setup>
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import data from '../data/qwen4-ista-coding.json'
import EnginePill from './EnginePill.vue'

const X0 = 0
const X1 = 409600
const XTICKS = [0, 65536, 131072, 196608, 262144, 327680, 393216]
const YMAX_PREFILL = 2400
const YMAX_DECODE = 120
const YGRID_SPEED = [
  { prefill: 0, decode: 0 },
  { prefill: 800, decode: 40 },
  { prefill: 1600, decode: 80 },
  { prefill: 2400, decode: 120 },
]
const YMAX_VRAM = 3200
const YGRID_VRAM = [0, 800, 1600, 2400, 3200]
const VRAM_FLOOR = 300

const fmt = new Intl.NumberFormat('en', { maximumFractionDigits: 1 })
const fmtInt = new Intl.NumberFormat('en')
const kTick = (v) => (v === 0 ? '0' : `${Math.round(v / 1024)}K`)

const diamondPath = (x, y, r = 4.0) => {
  const f = (n) => n.toFixed(1)
  return `M${f(x)} ${f(y - r)}L${f(x + r)} ${f(y)}L${f(x)} ${f(y + r)}L${f(x - r)} ${f(y)}z`
}

const sweep = data.depthSweep
const points = sweep.points
const stop = sweep.safetyStop
const projectedTargetTokens = stop.notStartedNextAllocationTokens - 2048

const speedBox = ref(null)
const vramBox = ref(null)
const speedW = ref(460)
const vramW = ref(460)
const height = 256
const padSpeed = { top: 30, right: 42, bottom: 42, left: 48 }
const padVram = { top: 30, right: 20, bottom: 42, left: 52 }

const xMap = (tok, w, pad) => pad.left + ((tok - X0) / (X1 - X0)) * (w - pad.left - pad.right)
const yMap = (v, ymax, pad) => pad.top + (height - pad.top - pad.bottom) - (v / ymax) * (height - pad.top - pad.bottom)
const baseSpeedY = yMap(0, YMAX_PREFILL, padSpeed)
const baseVramY = yMap(0, YMAX_VRAM, padVram)

const speedTicks = computed(() => (speedW.value < 380 ? [0, 131072, 262144, 393216] : XTICKS))
const vramTicks = computed(() => (vramW.value < 380 ? [0, 131072, 262144, 393216] : XTICKS))

const speedPlotted = computed(() =>
  points.map((p) => ({
    ...p,
    cx: xMap(p.speedPromptTokens, speedW.value, padSpeed),
    cyP: yMap(p.prefill, YMAX_PREFILL, padSpeed),
    cyD: yMap(p.decode, YMAX_DECODE, padSpeed),
  })),
)
const prefillLine = computed(() => speedPlotted.value.map((p) => `${p.cx.toFixed(1)},${p.cyP.toFixed(1)}`).join(' '))
const decodeLine = computed(() => speedPlotted.value.map((p) => `${p.cx.toFixed(1)},${p.cyD.toFixed(1)}`).join(' '))
const speedStopX = computed(() => xMap(stop.lastTestedAllocationTokens, speedW.value, padSpeed))

const vramPlotted = computed(() =>
  points.map((p) => ({
    ...p,
    cx: xMap(p.speedPromptTokens, vramW.value, padVram),
    cyV: yMap(p.minFreeVramMib, YMAX_VRAM, padVram),
  })),
)
const vramLine = computed(() => vramPlotted.value.map((p) => `${p.cx.toFixed(1)},${p.cyV.toFixed(1)}`).join(' '))
const vramStopX = computed(() => xMap(stop.lastTestedAllocationTokens, vramW.value, padVram))
const projX = computed(() => xMap(projectedTargetTokens, vramW.value, padVram))
const projY = computed(() => yMap(stop.notStartedPredictedMinFreeVramMib, YMAX_VRAM, padVram))
const lastVramPoint = computed(() => vramPlotted.value[vramPlotted.value.length - 1])

const active = ref(null)
const pinnedMetric = ref(null)
const hoverMetric = ref(null)
const focusMetric = computed(() => hoverMetric.value ?? pinnedMetric.value)

const toggleMetric = (m) => {
  pinnedMetric.value = pinnedMetric.value === m ? null : m
  hoverMetric.value = null
}

const readout = computed(() => {
  const p = active.value
  if (!p) return null
  const reuse = p.reusedFromSizing ? ' (reused cache-3g speed receipt)' : ''
  return {
    head: `Allocation ${fmtInt.format(p.allocationTokens)}, ${fmtInt.format(p.speedPromptTokens)} speed tokens${reuse}`,
    body: `${fmt.format(p.prefill)} prefill and ${fmt.format(p.decode)} decode tok/s (${p.ttftSec.toFixed(2)} s TTFT, xhigh), exact recall pass at ${fmtInt.format(p.sentinelPromptTokens)} tokens (thinking off), ${fmtInt.format(p.minFreeVramMib)} MiB free VRAM, ${fmt.format(p.minAvailableRamMib)} MiB MemAvailable, ${p.peakFullPsiAvg10Pct.toFixed(2)}% peak full PSI, 0.0 MiB scope swap.`,
  }
})

let observer
onMounted(() => {
  const measure = () => {
    if (speedBox.value) speedW.value = Math.max(280, Math.round(speedBox.value.clientWidth))
    if (vramBox.value) vramW.value = Math.max(280, Math.round(vramBox.value.clientWidth))
  }
  measure()
  observer = new ResizeObserver(measure)
  if (speedBox.value) observer.observe(speedBox.value)
  if (vramBox.value) observer.observe(vramBox.value)
})
onBeforeUnmount(() => observer?.disconnect())
</script>

<template>
  <figure class="dc pc pc-sizing" :class="{ 'has-focus': focusMetric != null }">
    <div class="pc-head pc-head-sizing">
      <div class="pc-head-row">
        <EnginePill server="strata" />
        <h3>ISTA IQ3_XXS-GSQ-RCO FP16 depth sweep at fixed 3.430 GiB cache (16 verified points)</h3>
      </div>
      <span class="pc-units">
        Locked 3,115 GPU expert slots, full 11.28 GiB pinned RAM arena, FP16 KV, p2048, xhigh 128-token speed probes, separate thinking-off exact recall
      </span>
    </div>

    <ul class="dc-legend pc-legend" aria-label="Throughput overlay filter">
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
          <h4>Cold prefill and decode throughput</h4>
          <span class="pc-units">Independent left (0 to 2,400) and right (0 to 120) axes across 4,082 to 382,965 input tokens</span>
        </div>
        <div ref="speedBox" class="dc-plot">
          <svg
            :width="speedW"
            :height="height"
            :viewBox="`0 0 ${speedW} ${height}`"
            role="img"
            aria-label="Dual-axis overlay of ISTA IQ3_XXS-GSQ-RCO FP16 cold prefill and decode throughput across 16 measured depths from 4,082 to 382,965 input tokens at fixed 3.430 GiB actual GPU expert cache. Prefill peaks at 2,098.8 tok/s at 16,380 tokens and holds 1,696.7 tok/s at 382,965 tokens. Decode peaks at 104.4 tok/s and holds 85.8 tok/s at 382,965 tokens. All 16 points passed thinking-off exact recall. Allocation 393,216 was not run."
          >
            <g class="dc-grid">
              <line
                v-for="g in YGRID_SPEED"
                :key="`sgy-${g.prefill}`"
                :x1="padSpeed.left"
                :x2="speedW - padSpeed.right"
                :y1="yMap(g.prefill, YMAX_PREFILL, padSpeed)"
                :y2="yMap(g.prefill, YMAX_PREFILL, padSpeed)"
              />
              <line
                v-for="t in speedTicks"
                :key="`sgx-${t}`"
                class="pc-grid-v"
                :x1="xMap(t, speedW, padSpeed)"
                :x2="xMap(t, speedW, padSpeed)"
                :y1="padSpeed.top"
                :y2="baseSpeedY"
              />
            </g>

            <rect
              class="pc-stop-band"
              :x="speedStopX"
              :y="padSpeed.top"
              :width="Math.max(0, speedW - padSpeed.right - speedStopX)"
              :height="baseSpeedY - padSpeed.top"
            />
            <line
              class="pc-stop-line"
              :x1="speedStopX"
              :x2="speedStopX"
              :y1="padSpeed.top"
              :y2="baseSpeedY"
            />
            <text
              class="pc-stop-note"
              :x="speedStopX - 6"
              :y="padSpeed.top + 13"
              text-anchor="end"
            >
              393K alloc not run
            </text>

            <line
              v-if="active"
              class="pc-guide"
              :x1="xMap(active.speedPromptTokens, speedW, padSpeed)"
              :x2="xMap(active.speedPromptTokens, speedW, padSpeed)"
              :y1="padSpeed.top"
              :y2="baseSpeedY"
            />

            <g class="dc-axis">
              <text
                v-for="g in YGRID_SPEED"
                :key="`sty-p-${g.prefill}`"
                class="pc-axis-prefill"
                :x="padSpeed.left - 8"
                :y="yMap(g.prefill, YMAX_PREFILL, padSpeed) + 4"
                text-anchor="end"
              >
                {{ fmtInt.format(g.prefill) }}
              </text>
              <text
                v-for="g in YGRID_SPEED"
                :key="`sty-d-${g.decode}`"
                class="pc-axis-decode"
                :x="speedW - padSpeed.right + 8"
                :y="yMap(g.decode, YMAX_DECODE, padSpeed) + 4"
                text-anchor="start"
              >
                {{ g.decode }}
              </text>
              <text
                v-for="(t, i) in speedTicks"
                :key="`stx-${t}`"
                :x="xMap(t, speedW, padSpeed)"
                :y="baseSpeedY + 17"
                :text-anchor="i === 0 ? 'start' : i === speedTicks.length - 1 ? 'end' : 'middle'"
              >
                {{ kTick(t) }}
              </text>
              <text class="dc-title pc-axis-prefill" :x="2" :y="padSpeed.top - 10" text-anchor="start">prefill tok/s</text>
              <text class="dc-title pc-axis-decode" :x="speedW - 2" :y="padSpeed.top - 10" text-anchor="end">decode tok/s</text>
              <text class="dc-title" :x="speedW - padSpeed.right" :y="height - 3" text-anchor="end">cold prompt depth (tokens)</text>
            </g>

            <g class="dc-series pc-series pc-m-decode" :class="{ 'is-focus': focusMetric === 'decode' }">
              <polyline :points="decodeLine" stroke-dasharray="6 4" />
              <g
                v-for="p in speedPlotted"
                :key="`sd-${p.targetTokens}`"
                class="pc-pt"
                tabindex="0"
                role="button"
                :aria-label="`Decode at ${fmtInt.format(p.speedPromptTokens)} tokens: ${fmt.format(p.decode)} tok/s, prefill ${fmt.format(p.prefill)} tok/s, ${fmtInt.format(p.minFreeVramMib)} MiB free VRAM`"
                @mouseenter="active = p"
                @mouseleave="active = null"
                @focus="active = p"
                @blur="active = null"
              >
                <circle class="pc-hit" :cx="p.cx" :cy="p.cyD" r="9" />
                <circle v-if="active?.targetTokens === p.targetTokens" class="pc-winner-ring" :cx="p.cx" :cy="p.cyD" r="6.8" />
                <path class="pc-mk-shape" :d="diamondPath(p.cx, p.cyD, 3.6)" />
                <title>{{ fmtInt.format(p.speedPromptTokens) }} tokens: {{ fmt.format(p.decode) }} decode tok/s</title>
              </g>
            </g>

            <g class="dc-series pc-series dc-e-strata is-primary" :class="{ 'is-focus': focusMetric === 'prefill' }">
              <polyline :points="prefillLine" />
              <g
                v-for="p in speedPlotted"
                :key="`sp-${p.targetTokens}`"
                class="pc-pt"
                tabindex="0"
                role="button"
                :aria-label="`Prefill at ${fmtInt.format(p.speedPromptTokens)} tokens: ${fmt.format(p.prefill)} tok/s, decode ${fmt.format(p.decode)} tok/s, ${fmtInt.format(p.minFreeVramMib)} MiB free VRAM`"
                @mouseenter="active = p"
                @mouseleave="active = null"
                @focus="active = p"
                @blur="active = null"
              >
                <circle class="pc-hit" :cx="p.cx" :cy="p.cyP" r="9" />
                <circle v-if="active?.targetTokens === p.targetTokens" class="pc-winner-ring" :cx="p.cx" :cy="p.cyP" r="6.8" />
                <circle class="pc-dot" :cx="p.cx" :cy="p.cyP" r="3.4" />
                <title>{{ fmtInt.format(p.speedPromptTokens) }} tokens: {{ fmt.format(p.prefill) }} prefill tok/s</title>
              </g>
            </g>
          </svg>
        </div>
        <p class="pc-peek">
          Final rung (385,024 alloc, 382,965 speed tokens): <strong>1,696.7</strong> prefill and <strong>85.8</strong> decode tok/s; <strong>16/16</strong> exact recall through <strong>382,959</strong> tokens.
        </p>
      </section>

      <section class="pc-panel">
        <div class="pc-head">
          <h4>Minimum free VRAM headroom</h4>
          <span class="pc-units">MiB free across escalating --max-context allocations; 300 MiB safety floor shaded</span>
        </div>
        <div ref="vramBox" class="dc-plot">
          <svg
            :width="vramW"
            :height="height"
            :viewBox="`0 0 ${vramW} ${height}`"
            role="img"
            aria-label="Minimum free VRAM across 16 measured depths of ISTA IQ3_XXS-GSQ-RCO FP16 at fixed 3.430 GiB cache. Free VRAM holds 2,989 MiB across the ten 262,144-allocated rungs through 260,082 tokens, then steps down linearly to 407 MiB at allocation 385,024. The next 393,216 allocation projected 269 MiB free, below the 300 MiB floor, and was not run."
          >
            <g class="dc-grid">
              <line
                v-for="v in YGRID_VRAM"
                :key="`vgy-${v}`"
                :x1="padVram.left"
                :x2="vramW - padVram.right"
                :y1="yMap(v, YMAX_VRAM, padVram)"
                :y2="yMap(v, YMAX_VRAM, padVram)"
              />
              <line
                v-for="t in vramTicks"
                :key="`vgx-${t}`"
                class="pc-grid-v"
                :x1="xMap(t, vramW, padVram)"
                :x2="xMap(t, vramW, padVram)"
                :y1="padVram.top"
                :y2="baseVramY"
              />
            </g>

            <g class="dc-floor">
              <rect
                :x="padVram.left"
                :y="yMap(VRAM_FLOOR, YMAX_VRAM, padVram)"
                :width="vramW - padVram.left - padVram.right"
                :height="baseVramY - yMap(VRAM_FLOOR, YMAX_VRAM, padVram)"
              />
              <line
                :x1="padVram.left"
                :x2="vramW - padVram.right"
                :y1="yMap(VRAM_FLOOR, YMAX_VRAM, padVram)"
                :y2="yMap(VRAM_FLOOR, YMAX_VRAM, padVram)"
              />
              <text
                :x="padVram.left + 6"
                :y="yMap(VRAM_FLOOR, YMAX_VRAM, padVram) - 5"
                text-anchor="start"
              >
                300 MiB VRAM floor
              </text>
            </g>

            <line
              class="pc-stop-line"
              :x1="vramStopX"
              :x2="vramStopX"
              :y1="padVram.top"
              :y2="baseVramY"
            />

            <line
              v-if="active"
              class="pc-guide"
              :x1="xMap(active.speedPromptTokens, vramW, padVram)"
              :x2="xMap(active.speedPromptTokens, vramW, padVram)"
              :y1="padVram.top"
              :y2="baseVramY"
            />

            <g class="dc-axis">
              <text
                v-for="v in YGRID_VRAM"
                :key="`vty-${v}`"
                :x="padVram.left - 8"
                :y="yMap(v, YMAX_VRAM, padVram) + 4"
                text-anchor="end"
              >
                {{ fmtInt.format(v) }}
              </text>
              <text
                v-for="(t, i) in vramTicks"
                :key="`vtx-${t}`"
                :x="xMap(t, vramW, padVram)"
                :y="baseVramY + 17"
                :text-anchor="i === 0 ? 'start' : i === vramTicks.length - 1 ? 'end' : 'middle'"
              >
                {{ kTick(t) }}
              </text>
              <text class="dc-title" :x="padVram.left - 8" :y="padVram.top - 10" text-anchor="end">MiB free</text>
              <text class="dc-title" :x="vramW - padVram.right" :y="height - 3" text-anchor="end">cold prompt depth (tokens)</text>
            </g>

            <line
              class="pc-proj-link"
              :x1="lastVramPoint.cx"
              :y1="lastVramPoint.cyV"
              :x2="projX"
              :y2="projY"
            />
            <circle class="pc-proj-dot" :cx="projX" :cy="projY" r="3.6" />
            <text
              class="pc-stop-note"
              :x="vramStopX - 6"
              :y="yMap(760, YMAX_VRAM, padVram)"
              text-anchor="end"
            >
              393K proj. 269 MiB
            </text>

            <g class="dc-series pc-series dc-e-strata is-primary">
              <polyline :points="vramLine" />
              <g
                v-for="p in vramPlotted"
                :key="`sv-${p.targetTokens}`"
                class="pc-pt"
                tabindex="0"
                role="button"
                :aria-label="`Free VRAM at ${fmtInt.format(p.speedPromptTokens)} tokens (allocation ${fmtInt.format(p.allocationTokens)}): ${fmtInt.format(p.minFreeVramMib)} MiB free`"
                @mouseenter="active = p"
                @mouseleave="active = null"
                @focus="active = p"
                @blur="active = null"
              >
                <circle class="pc-hit" :cx="p.cx" :cy="p.cyV" r="9" />
                <circle v-if="active?.targetTokens === p.targetTokens" class="pc-winner-ring" :cx="p.cx" :cy="p.cyV" r="6.8" />
                <circle class="pc-dot" :cx="p.cx" :cy="p.cyV" r="3.4" />
                <title>Alloc {{ fmtInt.format(p.allocationTokens) }}: {{ fmtInt.format(p.minFreeVramMib) }} MiB free VRAM</title>
              </g>
            </g>
          </svg>
        </div>
        <p class="pc-peek">
          Headroom stepped from <strong>2,989 MiB</strong> at 262,144 alloc to <strong>407 MiB</strong> at 385,024. Next <strong>393,216</strong> alloc projected <strong>269 MiB</strong> free (not run; safety stop, not OOM or recall failure).
        </p>
      </section>
    </div>

    <p class="dc-readout" aria-live="polite">
      <template v-if="readout"><b>{{ readout.head }}.</b> {{ readout.body }}</template>
      <template v-else>Hover or tab to any of the 16 depths to inspect allocation, actual input tokens, prefill and decode tok/s, exact recall, VRAM headroom, and host memory telemetry.</template>
    </p>
    <figcaption class="dc-key">
      All 16 depth targets ran on Strata v0.2.29 (engine 0.1.77) with effective p2048, zero prompt reuse, zero draft tokens, and stable 12,110,307,328-byte pinned arena VMA. The 260,096 speed point reuses the matching cache-3g sizing receipt without duplicating that run. Scope swap and engine VmSwap stayed at zero while global host paging deltas were nonzero (max 1,402 paired swap-out pages).
    </figcaption>
  </figure>
</template>

<style scoped>
.pc-stop-band {
  fill: var(--ink-amber-soft);
}

.pc-stop-line {
  stroke: var(--ink-amber);
  stroke-width: 1.4;
  stroke-dasharray: 4 3;
}

.pc-stop-note {
  font-size: 10.5px;
  font-weight: 600;
  fill: var(--ink-amber);
}

.pc-proj-link {
  stroke: var(--ink-amber);
  stroke-width: 1.3;
  stroke-dasharray: 3 3;
}

.pc-proj-dot {
  fill: var(--vp-c-bg);
  stroke: var(--ink-amber);
  stroke-width: 1.8;
}
</style>
