<script setup>
import { onMounted, ref, useId } from 'vue'

const props = defineProps({
  group: { type: String, required: true },
  label: { type: String, default: '' },
  toggle: Boolean,
})

const control = ref(null)
const expanded = ref(false)
const controls = ref('')
const id = useId()
let rows = []

onMounted(() => {
  if (!props.toggle) return
  rows = [...control.value.closest('tbody').querySelectorAll(`[data-table-group="${props.group}"]`)]
    .filter((el) => el !== control.value)
    .map((el) => el.closest('tr'))
  rows.forEach((row, i) => {
    row.id = `${id}-row-${i}`
    row.hidden = true
  })
  controls.value = rows.map((row) => row.id).join(' ')
})

function toggleRows() {
  expanded.value = !expanded.value
  for (const row of rows) row.hidden = !expanded.value
}
</script>

<template>
  <button
    v-if="label"
    ref="control"
    type="button"
    class="table-disclosure"
    :data-table-group="group"
    :disabled="!controls"
    :aria-expanded="controls ? expanded : undefined"
    :aria-controls="controls || undefined"
    :aria-label="toggle ? `${expanded ? 'Hide' : 'Show'} more rows for ${label}` : `No other rows for ${label}`"
    @click="toggleRows"
  >
    <svg width="14" height="14" viewBox="0 0 14 14" aria-hidden="true">
      <path d="m5 3 4 4-4 4" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" />
    </svg>
  </button>
  <span v-else class="table-disclosure" :data-table-group="group" aria-hidden="true">
    <svg width="14" height="14" viewBox="0 0 14 14"><circle cx="7" cy="7" r="2" fill="currentColor" /></svg>
  </span>
</template>
