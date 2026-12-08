<script setup>
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import data from '../data/qwen4-full-ram-placement.json'
import EnginePill from './EnginePill.vue'

const X0 = 240000
const X1 = 542000
const YMAX_PREFILL = 2400
const YMAX_DECODE = 120
const YGRID = [
  { prefill: 0, decode: 0 },
  { prefill: 1000, decode: 50 },
  { prefill: 2000, decode: 100 },
]

const fmt = new Intl.NumberFormat('en', { maximumFractionDigits: 1 })
const fmtInt = new Intl.NumberFormat('en')

const diamondPath = (x, y, r = 4.5) => {
  const f = (n) => n.toFixed(1)
  return `M${f(x)} ${f(y - r)}L${f(x + r)} ${f(y)}L${f(x)} ${f(y + r)}L${f(x - r)} ${f(y)}z`
}

const climb = data.contextClimb
const box = ref(null)
const width = ref(640)
const height = 246
const pad = { top: 32, right: 44, bottom: 48, left: 48 }

const xPos = (tok) => pad.left + ((tok - X0) / (X1 - X0)) * (width.value - pad.left - pad.right)
const yPrefill = (v) => pad.top + (height - pad.top - pad.bottom) - (v / YMAX_PREFILL) * (height - pad.top - pad.bottom)
const yDecode = (v) => pad.top + (height - pad.top - pad.bottom) - (v / YMAX_DECODE) * (height - pad.top - pad.bottom)
const baseY = yPrefill(0)

const plotted = computed(() =>
  climb.rungs.map((r) => ({
    ...r,
    cx: xPos(r.speedTokens),
    cyP: yPrefill(r.prefill),
    cyD: yDecode(r.decode),
  })),
)
const prefillLine = computed(() => plotted.value.map((p) => `${p.cx.toFixed(1)},${p.cyP.toFixed(1)}`).join(' '))
const decodeLine = computed(() => plotted.value.map((p) => `${p.cx.toFixed(1)},${p.cyD.toFixed(1)}`).join(' '))

const active = ref(null)

const recallSummary = (r) => {
  if (r.recallStatus === 'pass') return 'strict exact recall pass'
  if (r.recallStatus === 'wrapped') return 'strict exact recall failed (wrapped sentinel; not a passing config)'
  return 'anchor cell (recall not run at 3 GiB)'
}

const readout = computed(() => {
  const r = active.value
  if (!r) return null
  return {
    head: `${r.label} (${fmtInt.format(r.speedTokens)} cold tokens, --max-context ${fmtInt.format(r.maxContext)})`,
    body: `${fmt.format(r.prefill)} prefill / ${fmt.format(r.decode)} decode tok/s · ${r.ttftSec.toFixed(2)} s TTFT / ${r.wallSec.toFixed(2)} s wall · ${fmtInt.format(r.minFreeVramMib)} MiB free VRAM · ${recallSummary(r)}`,
  }
})

let observer
onMounted(() => {
  const measure = () => {
    if (box.value) width.value = Math.max(280, Math.round(box.value.clientWidth))
  }
  measure()
  observer = new ResizeObserver(measure)
  if (box.value) observer.observe(box.value)
})
onBeforeUnmount(() => observer?.disconnect())
</script>

<template>
  <figure class="dc pc pc-climb">
    <div class="pc-head pc-head-sizing">
      <div class="pc-head-row">
        <EnginePill server="strata" />
        <h3>Exploratory 3.00 GiB cache climb (512K recall boundary)</h3>
      </div>
      <span class="pc-units">Pinned RAM arena, 2,126 GPU expert slots, int8 KV, p2048, no RoPE scaling, independent left and right scales (overlay)</span>
    </div>

    <div class="pc-climb-key" aria-hidden="true">
      <span class="dc-e-strata">
        <svg class="dc-line-key" width="22" height="10" viewBox="0 0 22 10">
          <line x1="1" x2="21" y1="5" y2="5" stroke-width="2.4" stroke-linecap="round" />
          <circle class="pc-mk" cx="11" cy="5" r="3.3" />
        </svg>
        Prefill (tok/s · left)
      </span>
      <span class="pc-m-decode">
        <svg class="dc-line-key" width="22" height="10" viewBox="0 0 22 10">
          <line x1="1" x2="21" y1="5" y2="5" stroke-width="2.1" stroke-dasharray="6 4" stroke-linecap="round" />
          <path class="pc-mk" :d="diamondPath(11, 5, 3.8)" />
        </svg>
        Decode (tok/s · right)
      </span>
    </div>

    <div ref="box" class="dc-plot">
      <svg
        :width="width"
        :height="height"
        :viewBox="`0 0 ${width} ${height}`"
        role="img"
        aria-label="Separate context climb at fixed 3.00 GiB GPU expert cache from 256K to 512K on RTX 5060 Ti 16 GB. Cold prefill moves from 2,034.9 tok/s at 260K to 1,891.5 at 384K and 1,734.8 at 512K; decode moves from 75.4 to 72.1 and 67.2 tok/s, with free VRAM stepping from 5,999 to 4,485 to 2,971 MiB."
      >
        <g class="dc-grid">
          <line
            v-for="g in YGRID"
            :key="`cgy-${g.prefill}`"
            :x1="pad.left"
            :x2="width - pad.right"
            :y1="yPrefill(g.prefill)"
            :y2="yPrefill(g.prefill)"
          />
          <line
            v-for="p in plotted"
            :key="`cgx-${p.label}`"
            class="pc-grid-v"
            :x1="p.cx"
            :x2="p.cx"
            :y1="pad.top"
            :y2="baseY"
          />
        </g>

        <line
          v-if="active"
          class="pc-guide"
          :x1="active.cx"
          :x2="active.cx"
          :y1="pad.top"
          :y2="baseY"
        />

        <g class="dc-axis">
          <text
            v-for="g in YGRID"
            :key="`cty-p-${g.prefill}`"
            class="pc-axis-prefill"
            :x="pad.left - 8"
            :y="yPrefill(g.prefill) + 4"
            text-anchor="end"
          >
            {{ fmtInt.format(g.prefill) }}
          </text>
          <text
            v-for="g in YGRID"
            :key="`cty-d-${g.decode}`"
            class="pc-axis-decode"
            :x="width - pad.right + 8"
            :y="yDecode(g.decode) + 4"
            text-anchor="start"
          >
            {{ g.decode }}
          </text>
          <template v-for="p in plotted" :key="`ctx-${p.label}`">
            <text :x="p.cx" :y="baseY + 17" text-anchor="middle">{{ p.label }}</text>
            <text class="pc-vram-sub" :x="p.cx" :y="baseY + 32" text-anchor="middle">
              {{ width < 380 ? `${(p.minFreeVramMib / 1024).toFixed(1)}G free` : `${fmtInt.format(p.minFreeVramMib)} MiB free` }}
            </text>
          </template>
          <text class="dc-title pc-axis-prefill" :x="2" :y="pad.top - 10" text-anchor="start">
            {{ width < 380 ? 'prefill' : 'prefill tok/s' }}
          </text>
          <text class="dc-title pc-axis-decode" :x="width - 2" :y="pad.top - 10" text-anchor="end">
            {{ width < 380 ? 'decode' : 'decode tok/s' }}
          </text>
        </g>

        <g class="dc-series pc-series pc-m-decode">
          <polyline :points="decodeLine" stroke-dasharray="6 4" />
          <g
            v-for="p in plotted"
            :key="`cd-${p.label}`"
            class="pc-pt"
            :class="{ 'is-active': active?.label === p.label }"
            tabindex="0"
            role="button"
            :aria-label="`${p.label} decode: ${fmt.format(p.decode)} tok/s, prefill ${fmt.format(p.prefill)} tok/s, ${fmtInt.format(p.minFreeVramMib)} MiB free VRAM`"
            @mouseenter="active = p"
            @mouseleave="active = null"
            @focus="active = p"
            @blur="active = null"
          >
            <circle class="pc-hit" :cx="p.cx" :cy="p.cyD" r="11" />
            <circle v-if="active?.label === p.label" class="pc-winner-ring" :cx="p.cx" :cy="p.cyD" r="7.5" />
            <path class="pc-mk-shape" :d="diamondPath(p.cx, p.cyD, 4.6)" />
            <title>{{ p.label }} · decode {{ fmt.format(p.decode) }} tok/s · {{ fmtInt.format(p.minFreeVramMib) }} MiB free</title>
          </g>
        </g>

        <g class="dc-series pc-series dc-e-strata is-primary">
          <polyline :points="prefillLine" />
          <g
            v-for="p in plotted"
            :key="`cp-${p.label}`"
            class="pc-pt"
            :class="{ 'is-active': active?.label === p.label }"
            tabindex="0"
            role="button"
            :aria-label="`${p.label} prefill: ${fmt.format(p.prefill)} tok/s, decode ${fmt.format(p.decode)} tok/s, ${fmtInt.format(p.minFreeVramMib)} MiB free VRAM`"
            @mouseenter="active = p"
            @mouseleave="active = null"
            @focus="active = p"
            @blur="active = null"
          >
            <circle class="pc-hit" :cx="p.cx" :cy="p.cyP" r="11" />
            <circle v-if="active?.label === p.label" class="pc-winner-ring" :cx="p.cx" :cy="p.cyP" r="7.5" />
            <circle class="pc-dot" :cx="p.cx" :cy="p.cyP" r="4.2" />
            <title>{{ p.label }} · prefill {{ fmt.format(p.prefill) }} tok/s · {{ fmtInt.format(p.minFreeVramMib) }} MiB free</title>
          </g>
        </g>
      </svg>
    </div>

    <p class="pc-peek">
      512K failed strict exact recall (wrapped sentinel; not a passing config, excluded from decode charts). 384K passed strict exact recall at <strong>1,891.5</strong> prefill / <strong>72.1</strong> decode tok/s · <strong>4,485 MiB</strong> free VRAM.
    </p>
    <p class="dc-readout" aria-live="polite">
      <template v-if="readout"><b>{{ readout.head }}</b> — {{ readout.body }}</template>
      <template v-else>Hover or tab to any rung to inspect exact input tokens, prefill/decode tok/s, TTFT, free VRAM, and recall status.</template>
    </p>
    <figcaption class="dc-key">
      Exploratory fixed 3.00 GiB cache climb (excluded from site decode charts; not mixed into the 260K cache-sizing curve). 256K reuses the 3.00 GiB anchor cell; 384K passed strict exact recall; 512K failed strict exact recall (wrapped sentinel) with no RoPE scaling.
    </figcaption>
  </figure>
</template>
