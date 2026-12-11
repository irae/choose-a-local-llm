<script setup>
import { withBase, useData } from 'vitepress'
import EnginePill from './EnginePill.vue'
const props = defineProps({
  base: { type: String, default: '' },
  quant: { type: String, default: '' },
  server: { type: String, default: '' },
  publisher: { type: String, default: '' },
  repo: { type: String, default: '' },
  drafter: { type: String, default: '' },
  offload: { type: String, default: '' },
  adapter: { type: String, default: '' },
  kv: { type: String, default: '' },
  effort: { type: String, default: '' },
  hardware: { type: String, default: '' },
  page: { type: String, default: '' },
  modelPage: { type: String, default: '' },
  hide: { type: String, default: '' },
  top: { type: Boolean, default: false },
  mark: { type: String, default: '' },
  quiet: Boolean,
  variant: { type: String, default: '' },
})

const MARKS = ['serving', 'best']
const EFFORTS = ['off', 'on', 'low', 'medium', 'high', 'xhigh', 'max']
const KVS = ['f16', 'q8_0', 'int8', 'q4_0', 'q4_0+bias']
const FIELDS = ['quant', 'server', 'publisher', 'drafter', 'kv', 'effort', 'hardware']
const name = `ModelSpec ${props.base || '?'} ${props.quant || ''}`.trim()

// `hide` lists the fields a line leaves out, comma separated: the rows
// under it name those. A hidden field is neither required nor shown.
const hidden = new Set(props.hide.split(',').map((s) => s.trim()).filter(Boolean))
for (const h of hidden) {
  if (!FIELDS.includes(h)) throw new Error(`${name}: hide="${h}" is not one of ${FIELDS.join(', ')}`)
}
const show = (f) => !hidden.has(f) && props[f]

if (!props.base) throw new Error(`${name}: missing base`)
for (const f of ['quant', 'server', 'publisher', 'kv', 'effort']) {
  if (!hidden.has(f) && !props[f]) throw new Error(`${name}: missing ${f} (or list it in hide)`)
}
if (show('publisher') && !props.repo) throw new Error(`${name}: a publisher needs its repo`)
if (props.repo && !/^[\w.-]+\/[\w.-]+$/.test(props.repo)) throw new Error(`${name}: repo "${props.repo}" is not owner/name`)
if (props.mark && !MARKS.includes(props.mark)) throw new Error(`${name}: mark "${props.mark}" is not one of ${MARKS.join(', ')}`)
if (props.kv && !KVS.includes(props.kv)) throw new Error(`${name}: kv "${props.kv}" is not one of ${KVS.join(', ')}`)
if (props.effort && !EFFORTS.includes(props.effort)) throw new Error(`${name}: effort "${props.effort}" is not one of ${EFFORTS.join(', ')}`)
if (props.drafter && !/^[a-z][a-z0-9]*(\/\d+)?$/.test(props.drafter)) {
  throw new Error(`${name}: drafter "${props.drafter}" must look like mtp/3, dflash2/6, or dspark`)
}

const card = props.repo ? `https://huggingface.co/${props.repo}` : ''
const { site } = useData()
const resolvePage = (p) => (p ? withBase(p + (site.value.cleanUrls ? '' : '.html')) : '')
const pageHref = resolvePage(props.page)
const modelHref = resolvePage(props.modelPage)
const title = show('quant') ? `${props.base} ${props.quant}` : props.base
const hasLead = show('server') || show('hardware')
const hasPills = show('drafter') || show('offload') || show('adapter') || show('kv') || show('effort')
</script>

<template>
  <span class="ms" :class="{ 'ms-top': top }">
    <span class="ms-name">
      <template v-if="modelHref && pageHref && show('quant')">
        <a class="ms-link" :href="modelHref">{{ base }}</a>{{ ' ' }}<a class="ms-link" :href="pageHref">{{ quant }}</a>
      </template>
      <a v-else-if="modelHref" class="ms-link" :href="modelHref">{{ title }}</a>
      <a v-else-if="pageHref" class="ms-link" :href="pageHref">{{ title }}</a>
      <template v-else>{{ title }}</template>
      <span v-if="show('publisher')" class="ms-pub"><span class="ms-dot" aria-hidden="true">·</span><a class="ms-publisher" :href="card" target="_blank" rel="noreferrer">{{ publisher }}</a></span>
      <span v-if="mark === 'serving'" class="ms-pill ms-serving" :class="{ 'ms-quiet': quiet }" title="The config I serve for this model file on this hardware">serving</span>
      <span v-else-if="mark === 'best'" class="ms-pill ms-best" title="The best config for this model file on this hardware">best</span>
    </span>
    <span v-if="hasLead || hasPills" class="ms-sub">
      <span v-if="show('hardware')" class="ms-hardware">{{ hardware }}</span>
      <EnginePill v-if="show('server')" :server="server" :variant="variant" />
      <span v-if="hasLead && hasPills" class="ms-divider" aria-hidden="true" />
      <span v-if="show('drafter')" class="ms-pill ms-drafter">{{ drafter }}</span>
      <span v-if="show('offload')" class="ms-pill ms-offload">{{ offload }}</span>
      <span v-if="show('adapter')" class="ms-pill">{{ adapter }}</span>
      <span v-if="show('kv')" class="ms-pill ms-kv">{{ kv }}</span>
      <span v-if="show('effort')" class="ms-pill ms-effort" :class="'ms-effort-' + effort">{{ effort }}</span>
    </span>
  </span>
</template>
