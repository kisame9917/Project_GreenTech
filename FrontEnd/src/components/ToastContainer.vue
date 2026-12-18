<script setup>
import { removeToast, toasts } from '../utils/toast.js'

const ICON_MAP = {
  success: 'bi-check-circle-fill text-success',
  danger: 'bi-exclamation-circle-fill text-danger',
  warning: 'bi-exclamation-triangle-fill text-warning',
  info: 'bi-info-circle-fill text-primary',
}
</script>

<template>
  <Teleport to="body">
    <div class="gt-toast-stack" aria-live="polite" aria-atomic="true">
      <TransitionGroup name="gt-toast">
        <div
          v-for="t in toasts"
          :key="t.id"
          class="gt-toast-item"
          :class="`gt-toast-${t.type}`"
          role="status"
        >
          <i class="bi fs-5 flex-shrink-0" :class="ICON_MAP[t.type] || ICON_MAP.success" />
          <span class="small fw-medium flex-grow-1">{{ t.message }}</span>
          <button type="button" class="btn-close btn-sm" aria-label="Đóng" @click="removeToast(t.id)" />
        </div>
      </TransitionGroup>
    </div>
  </Teleport>
</template>

<style scoped>
.gt-toast-stack {
  position: fixed;
  top: 1rem;
  right: 1rem;
  z-index: 1200;
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
  max-width: 360px;
  width: calc(100vw - 2rem);
  pointer-events: none;
}

.gt-toast-item {
  pointer-events: auto;
  display: flex;
  align-items: center;
  gap: 0.65rem;
  padding: 0.75rem 0.9rem;
  background: #ffffff;
  border: 1px solid #e2e8f0;
  border-left: 4px solid #198754;
  border-radius: 0.6rem;
  box-shadow: 0 10px 25px -5px rgba(15, 23, 42, 0.16);
  color: #0f172a;
}

.gt-toast-danger { border-left-color: #dc3545; }
.gt-toast-warning { border-left-color: #f59e0b; }
.gt-toast-info { border-left-color: #0d6efd; }

.gt-toast-enter-active,
.gt-toast-leave-active {
  transition: all 0.22s ease;
}

.gt-toast-enter-from,
.gt-toast-leave-to {
  opacity: 0;
  transform: translateX(24px);
}
</style>
