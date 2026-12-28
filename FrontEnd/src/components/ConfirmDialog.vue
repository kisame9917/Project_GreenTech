<script setup>
import { computed } from 'vue'
import { confirmState, resolveConfirm } from '../utils/confirm.js'

const resolvedKind = computed(() => {
  if (confirmState.icon) return confirmState.icon
  if (confirmState.variant === 'danger') return 'trash'
  if (confirmState.variant === 'warning') return 'switch'
  if (confirmState.variant === 'success') return 'check'
  return 'info'
})
</script>

<template>
  <Teleport to="body">
    <Transition name="gt-confirm-fade">
      <div v-if="confirmState.open" class="gt-confirm-backdrop" @click.self="resolveConfirm(false)">
        <div class="gt-confirm-dialog" role="dialog" aria-modal="true" aria-labelledby="gt-confirm-title">
          <div class="gt-confirm-body">
            <div class="gt-confirm-icon-ring" :class="`ring-${confirmState.variant}`">
              <div class="gt-confirm-icon" :class="`icon-${confirmState.variant}`">
                <!-- Delete / Trash duotone SVG -->
                <svg v-if="resolvedKind === 'trash'" viewBox="0 0 24 24" fill="none" class="gt-confirm-svg" aria-hidden="true">
                  <path d="M5 7h14l-1.1 12.2A2 2 0 0 1 15.9 21H8.1a2 2 0 0 1-2-1.8L5 7Z" fill="currentColor" opacity="0.18" />
                  <path d="M3.5 7h17M9.5 3.75h5a1 1 0 0 1 1 1V7h-7V4.75a1 1 0 0 1 1-1ZM6 7l1 12.2a2 2 0 0 0 2 1.8h6a2 2 0 0 0 2-1.8L18 7M10 11.25v5.5M14 11.25v5.5" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" />
                </svg>

                <!-- Status / Role switch duotone SVG -->
                <svg v-else-if="resolvedKind === 'switch'" viewBox="0 0 24 24" fill="none" class="gt-confirm-svg" aria-hidden="true">
                  <circle cx="12" cy="12" r="9" fill="currentColor" opacity="0.16" />
                  <path d="M16.5 9.25A5.25 5.25 0 0 0 7.4 7.7M7.5 14.75a5.25 5.25 0 0 0 9.1 1.55" stroke="currentColor" stroke-width="1.85" stroke-linecap="round" />
                  <path d="M16.75 6.25v3.25H13.5M7.25 17.75V14.5h3.25" stroke="currentColor" stroke-width="1.85" stroke-linecap="round" stroke-linejoin="round" />
                </svg>

                <!-- Save / Create shield-check duotone SVG -->
                <svg v-else-if="resolvedKind === 'check'" viewBox="0 0 24 24" fill="none" class="gt-confirm-svg" aria-hidden="true">
                  <path d="M12 3 5.25 5.75v5.6c0 4.55 2.9 8.55 6.75 9.65 3.85-1.1 6.75-5.1 6.75-9.65v-5.6L12 3Z" fill="currentColor" opacity="0.18" />
                  <path d="M12 3 5.25 5.75v5.6c0 4.55 2.9 8.55 6.75 9.65 3.85-1.1 6.75-5.1 6.75-9.65v-5.6L12 3Z" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round" />
                  <path d="m9.25 12.1 2 2 3.75-4" stroke="currentColor" stroke-width="1.95" stroke-linecap="round" stroke-linejoin="round" />
                </svg>

                <!-- Default info/sparkle duotone SVG -->
                <svg v-else viewBox="0 0 24 24" fill="none" class="gt-confirm-svg" aria-hidden="true">
                  <circle cx="12" cy="12" r="9" fill="currentColor" opacity="0.16" />
                  <circle cx="12" cy="12" r="9" stroke="currentColor" stroke-width="1.8" />
                  <path d="M12 11v5M12 8h.01" stroke="currentColor" stroke-width="2" stroke-linecap="round" />
                </svg>
              </div>
            </div>

            <div class="min-w-0 pt-1">
              <h3 id="gt-confirm-title" class="h6 fw-bold mb-1 text-dark">{{ confirmState.title }}</h3>
              <p class="small text-muted mb-0 lh-base">{{ confirmState.message }}</p>
            </div>
          </div>

          <div class="gt-confirm-footer">
            <button type="button" class="btn btn-outline-secondary btn-sm px-3" @click="resolveConfirm(false)">
              {{ confirmState.cancelText }}
            </button>
            <button
              type="button"
              class="btn btn-sm px-3 fw-semibold"
              :class="`btn-${confirmState.variant}`"
              @click="resolveConfirm(true)"
            >
              {{ confirmState.confirmText }}
            </button>
          </div>
        </div>
      </div>
    </Transition>
  </Teleport>
</template>

<style scoped>
.gt-confirm-backdrop {
  position: fixed;
  inset: 0;
  z-index: 1150;
  background: rgba(15, 23, 42, 0.5);
  backdrop-filter: blur(2px);
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 1rem;
}

.gt-confirm-dialog {
  width: 100%;
  max-width: 430px;
  background: #ffffff;
  border-radius: 0.9rem;
  box-shadow: 0 24px 56px rgba(15, 23, 42, 0.24);
  overflow: hidden;
  border: 1px solid rgba(226, 232, 240, 0.9);
}

.gt-confirm-body {
  display: flex;
  align-items: flex-start;
  gap: 1rem;
  padding: 1.35rem 1.35rem 1.25rem;
}

.gt-confirm-icon-ring {
  width: 52px;
  height: 52px;
  border-radius: 14px;
  padding: 5px;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.gt-confirm-icon {
  width: 100%;
  height: 100%;
  border-radius: 10px;
  display: inline-flex;
  align-items: center;
  justify-content: center;
}

.gt-confirm-svg {
  width: 24px;
  height: 24px;
}

.ring-danger {
  background: rgba(254, 226, 226, 0.55);
}
.icon-danger {
  background: linear-gradient(135deg, #fee2e2 0%, #fecaca 100%);
  color: #dc2626;
  box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.7);
}

.ring-warning {
  background: rgba(254, 243, 199, 0.6);
}
.icon-warning {
  background: linear-gradient(135deg, #fef3c7 0%, #fde68a 100%);
  color: #d97706;
  box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.7);
}

.ring-success {
  background: rgba(220, 252, 231, 0.65);
}
.icon-success {
  background: linear-gradient(135deg, #dcfce7 0%, #bbf7d0 100%);
  color: #15803d;
  box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.7);
}

.ring-primary {
  background: rgba(219, 234, 254, 0.65);
}
.icon-primary {
  background: linear-gradient(135deg, #dbeafe 0%, #bfdbfe 100%);
  color: #1d4ed8;
  box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.7);
}

.gt-confirm-footer {
  display: flex;
  justify-content: flex-end;
  gap: 0.5rem;
  padding: 0.9rem 1.35rem;
  background: #f8fafc;
  border-top: 1px solid #e2e8f0;
}

.gt-confirm-fade-enter-active,
.gt-confirm-fade-leave-active {
  transition: opacity 0.16s ease;
}
.gt-confirm-fade-enter-active .gt-confirm-dialog,
.gt-confirm-fade-leave-active .gt-confirm-dialog {
  transition: transform 0.18s cubic-bezier(0.16, 1, 0.3, 1), opacity 0.16s ease;
}
.gt-confirm-fade-enter-from,
.gt-confirm-fade-leave-to {
  opacity: 0;
}
.gt-confirm-fade-enter-from .gt-confirm-dialog,
.gt-confirm-fade-leave-to .gt-confirm-dialog {
  transform: scale(0.95) translateY(4px);
  opacity: 0;
}
</style>
