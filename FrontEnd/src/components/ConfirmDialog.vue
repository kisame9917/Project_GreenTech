<script setup>
import { confirmState, resolveConfirm } from '../utils/confirm.js'
</script>

<template>
  <Teleport to="body">
    <div v-if="confirmState.open" class="gt-confirm-backdrop" @click.self="resolveConfirm(false)">
      <div class="gt-confirm-dialog" role="dialog" aria-modal="true" aria-labelledby="gt-confirm-title">
        <div class="gt-confirm-body">
          <div class="gt-confirm-icon" :class="`icon-${confirmState.variant}`">
            <i class="bi bi-exclamation-triangle-fill" />
          </div>
          <div class="min-w-0">
            <h3 id="gt-confirm-title" class="h6 fw-bold mb-1">{{ confirmState.title }}</h3>
            <p class="small text-muted mb-0">{{ confirmState.message }}</p>
          </div>
        </div>
        <div class="gt-confirm-footer">
          <button type="button" class="btn btn-outline-secondary btn-sm px-3" @click="resolveConfirm(false)">
            {{ confirmState.cancelText }}
          </button>
          <button
            type="button"
            class="btn btn-sm px-3"
            :class="`btn-${confirmState.variant}`"
            @click="resolveConfirm(true)"
          >
            {{ confirmState.confirmText }}
          </button>
        </div>
      </div>
    </div>
  </Teleport>
</template>

<style scoped>
.gt-confirm-backdrop {
  position: fixed;
  inset: 0;
  z-index: 1150;
  background: rgba(15, 23, 42, 0.52);
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 1rem;
}

.gt-confirm-dialog {
  width: 100%;
  max-width: 420px;
  background: #ffffff;
  border-radius: 0.75rem;
  box-shadow: 0 20px 50px rgba(15, 23, 42, 0.25);
  overflow: hidden;
}

.gt-confirm-body {
  display: flex;
  align-items: flex-start;
  gap: 0.9rem;
  padding: 1.25rem;
}

.gt-confirm-icon {
  width: 40px;
  height: 40px;
  border-radius: 50%;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  font-size: 1.15rem;
  flex-shrink: 0;
}

.icon-danger {
  background: #fee2e2;
  color: #dc2626;
}

.icon-warning {
  background: #fef3c7;
  color: #d97706;
}

.gt-confirm-footer {
  display: flex;
  justify-content: flex-end;
  gap: 0.5rem;
  padding: 0.85rem 1.25rem;
  background: #f8fafc;
  border-top: 1px solid #e2e8f0;
}
</style>
