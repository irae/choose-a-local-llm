<script setup>
import { computed } from 'vue'

const props = defineProps({ server: { type: String, required: true } })

// Monograms are plain letters, not the engines' logos. `mlx` is the old data
// name of mlx_lm.server.
const ENGINES = {
  'llama-server': { id: 'llama', mark: 'll' },
  strata: { id: 'strata', mark: 'St' },
  'prism-llama': { id: 'prism', mark: 'pr' },
  'mlx_lm.server': { id: 'mlx', mark: 'mx' },
  omlx: { id: 'omlx', mark: 'om' },
  lms: { id: 'lms', mark: 'lm' },
}
const name = computed(() => (props.server === 'mlx' ? 'mlx_lm.server' : props.server))
const engine = computed(() => {
  const e = ENGINES[name.value]
  if (!e) throw new Error(`EnginePill: unknown engine "${props.server}"`)
  return e
})
</script>

<template>
  <span class="eng" :class="`eng-${engine.id}`"><i aria-hidden="true">{{ engine.mark }}</i>{{ name }}</span>
</template>
