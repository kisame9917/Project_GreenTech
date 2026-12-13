<script setup>
// Khung bộ lọc dùng chung: thu gọn được, nút Lọc / Xóa lọc. Các ô nhập đặt trong slot mặc định.
import { ref } from 'vue'

defineProps({ activeCount: { type: Number, default: 0 } })
const emit = defineEmits(['apply', 'clear'])
const open = ref(window.innerWidth >= 768) // mobile: thu gọn sẵn để thấy bảng
</script>

<template>
  <section class="gt-card gt-filter">
    <button type="button" class="gt-filter-head" :aria-expanded="open" @click="open = !open">
      <span class="d-flex align-items-center gap-2 fw-semibold">
        <i class="bi bi-funnel" /> Bộ lọc
        <span v-if="activeCount" class="badge rounded-pill gt-badge-soft">{{ activeCount }} đang áp dụng</span>
      </span>
      <i class="bi bi-chevron-down gt-filter-chevron" :class="{ open }" />
    </button>

    <form v-show="open" class="gt-filter-body" @submit.prevent="emit('apply')">
      <div class="row g-3"><slot /></div>
      <div class="gt-filter-actions">
        <button type="button" class="btn btn-outline-secondary btn-sm" @click="emit('clear')">Xóa lọc</button>
        <button type="submit" class="btn btn-success btn-sm px-3"><i class="bi bi-search me-1" />Lọc</button>
      </div>
    </form>
  </section>
</template>
