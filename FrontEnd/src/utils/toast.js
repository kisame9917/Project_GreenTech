import { ref } from 'vue'

export const toasts = ref([])

let nextId = 1

export function showToast(message, type = 'success', duration = 3000) {
  const id = nextId++
  toasts.value.push({ id, message, type })
  if (duration > 0) {
    setTimeout(() => removeToast(id), duration)
  }
}

export function removeToast(id) {
  toasts.value = toasts.value.filter((t) => t.id !== id)
}
