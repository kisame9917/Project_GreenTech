<script setup>
defineProps({
  title: {
    type: String,
    required: true,
  },
  icon: {
    type: String,
    default: 'bi-grid',
  },
})
</script>

<template>
  <section class="gt-placeholder-card d-flex flex-column align-items-center justify-content-center text-center p-4">
    <div class="gt-placeholder-icon mb-3">
      <i class="bi" :class="icon" aria-hidden="true" />
    </div>
    <h1 class="h5 fw-bold mb-1" style="color: var(--gt-brand-700)">{{ title }}</h1>
    <p class="small text-muted mb-0">
      Nội dung trang <strong>{{ title }}</strong> sẽ được thiết kế ở bước tiếp theo.
    </p>
  </section>
</template>
