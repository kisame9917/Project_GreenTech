import { reactive } from 'vue'

export const confirmState = reactive({
  open: false,
  title: 'Xác nhận',
  message: '',
  confirmText: 'Xác nhận',
  cancelText: 'Hủy',
  variant: 'danger',
  resolve: null,
})

export function confirmDialog({
  title = 'Xác nhận xóa',
  message = 'Bạn có chắc chắn muốn thực hiện thao tác này?',
  confirmText = 'Xóa',
  cancelText = 'Hủy',
  variant = 'danger',
} = {}) {
  return new Promise((resolve) => {
    confirmState.title = title
    confirmState.message = message
    confirmState.confirmText = confirmText
    confirmState.cancelText = cancelText
    confirmState.variant = variant
    confirmState.resolve = resolve
    confirmState.open = true
  })
}

export function resolveConfirm(result) {
  confirmState.open = false
  if (confirmState.resolve) {
    confirmState.resolve(result)
    confirmState.resolve = null
  }
}
