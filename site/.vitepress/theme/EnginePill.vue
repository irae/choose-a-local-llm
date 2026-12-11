<script setup>
import { computed } from 'vue'
import { ENGINES, engineId } from './engines.js'

const props = defineProps({ server: { type: String, required: true }, variant: { type: String, default: '' } })

const name = computed(() => (props.server === 'mlx' ? 'mlx_lm.server' : props.server))
const engine = computed(() => {
  const e = ENGINES[name.value]
  if (!e) throw new Error(`EnginePill: unknown engine "${props.server}"`)
  return { ...e, id: engineId(name.value, props.variant) }
})
</script>

<template>
  <span class="eng" :class="`eng-${engine.id}`"><i aria-hidden="true">{{ engine.mark }}</i>{{ name }}</span>
</template>
