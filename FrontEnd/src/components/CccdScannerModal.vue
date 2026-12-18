<script setup>
import { nextTick, onBeforeUnmount, ref, watch } from 'vue'
import { parseCccdQr } from '../utils/cccdParser.js'

const props = defineProps({
  open: { type: Boolean, default: false },
})

const emit = defineEmits(['close', 'scanned'])

const READER_ID = 'gt-cccd-qr-reader'
const activeTab = ref('camera') // 'camera' | 'upload'
const cameraStarting = ref(false)
const cameraRunning = ref(false)
const scanningFile = ref(false)
const errorMessage = ref('')
const fileInputRef = ref(null)

let html5Qrcode = null
let isHandlingResult = false

async function stopScanner() {
  if (!html5Qrcode) {
    cameraRunning.value = false
    return
  }
  try {
    if (html5Qrcode.isScanning) {
      await html5Qrcode.stop()
    }
  } catch {
    // ignore stop errors
  }
  try {
    html5Qrcode.clear()
  } catch {
    // ignore clear errors
  }
  html5Qrcode = null
  cameraRunning.value = false
}

async function getOrCreateScanner() {
  if (!html5Qrcode) {
    const { Html5Qrcode, Html5QrcodeSupportedFormats } = await import('html5-qrcode')
    html5Qrcode = new Html5Qrcode(READER_ID, {
      formatsToSupport: [Html5QrcodeSupportedFormats.QR_CODE],
      verbose: false,
    })
  }
  return html5Qrcode
}

async function handleDecodedText(decodedText) {
  if (isHandlingResult) return
  isHandlingResult = true
  try {
    const parsed = parseCccdQr(decodedText)
    await stopScanner()
    emit('scanned', parsed)
    emit('close')
  } catch (err) {
    errorMessage.value = err.message || 'Mã QR không hợp lệ.'
  } finally {
    isHandlingResult = false
  }
}

async function startCamera() {
  errorMessage.value = ''
  cameraStarting.value = true
  await stopScanner()
  await nextTick()

  try {
    const scanner = await getOrCreateScanner()
    await scanner.start(
      { facingMode: 'environment' },
      {
        fps: 10,
        qrbox: { width: 240, height: 240 },
        aspectRatio: 1.333,
      },
      (decodedText) => {
        handleDecodedText(decodedText)
      },
      () => {
        // ignore per-frame scan misses
      },
    )
    cameraRunning.value = true
  } catch (err) {
    const msg = String(err?.message || err || '')
    if (msg.includes('NotAllowedError') || msg.includes('Permission')) {
      errorMessage.value = 'Trình duyệt chưa được cấp quyền truy cập Camera. Vui lòng cho phép quyền Camera hoặc chuyển sang tab Tải ảnh CCCD.'
    } else if (msg.includes('NotFoundError') || msg.includes('Requested device not found')) {
      errorMessage.value = 'Không tìm thấy Camera trên thiết bị này. Bạn có thể chuyển sang tab Tải ảnh CCCD.'
    } else {
      errorMessage.value = 'Không thể khởi động Camera. Vui lòng thử lại hoặc dùng tab Tải ảnh CCCD.'
    }
  } finally {
    cameraStarting.value = false
  }
}

async function switchTab(tab) {
  if (activeTab.value === tab) return
  errorMessage.value = ''
  activeTab.value = tab
  if (tab === 'camera') {
    await startCamera()
  } else {
    await stopScanner()
  }
}

async function handleFileChange(event) {
  const file = event.target.files?.[0]
  if (!file) return

  errorMessage.value = ''
  scanningFile.value = true
  try {
    await stopScanner()
    await nextTick()
    const scanner = await getOrCreateScanner()
    const decodedText = await scanner.scanFile(file, false)
    await handleDecodedText(decodedText)
  } catch (err) {
    const msg = String(err?.message || err || '')
    if (msg.includes('Mã QR') || msg.includes('Số CCCD') || msg.includes('Ngày sinh') || msg.includes('họ tên')) {
      errorMessage.value = msg
    } else {
      errorMessage.value = 'Không tìm thấy mã QR CCCD rõ nét trong ảnh. Vui lòng chọn ảnh chụp rõ mã QR ở góc trên bên phải mặt trước CCCD.'
    }
  } finally {
    scanningFile.value = false
    if (fileInputRef.value) {
      fileInputRef.value.value = ''
    }
  }
}

async function handleClose() {
  await stopScanner()
  emit('close')
}

watch(
  () => props.open,
  async (isOpen) => {
    if (isOpen) {
      errorMessage.value = ''
      activeTab.value = 'camera'
      await startCamera()
    } else {
      await stopScanner()
    }
  },
)

onBeforeUnmount(() => {
  stopScanner()
})
</script>

<template>
  <Teleport to="body">
    <div v-if="open" class="gt-scanner-backdrop" @click.self="handleClose">
      <div class="gt-scanner-dialog" role="dialog" aria-modal="true" aria-labelledby="cccd-scanner-title">
        <div class="gt-scanner-header">
          <div class="d-flex align-items-center gap-2">
            <i class="bi bi-qr-code-scan text-success fs-5" />
            <div>
              <h3 id="cccd-scanner-title" class="h6 fw-bold mb-0">Quét mã QR CCCD</h3>
              <p class="small text-muted mb-0">Đưa mã QR ở góc trên bên phải mặt trước CCCD vào khung</p>
            </div>
          </div>
          <button type="button" class="btn-close" aria-label="Đóng" @click="handleClose" />
        </div>

        <div class="gt-scanner-body">
          <div class="btn-group w-100 mb-3" role="group" aria-label="Chế độ quét CCCD">
            <button
              type="button"
              class="btn btn-sm"
              :class="activeTab === 'camera' ? 'btn-success' : 'btn-outline-secondary'"
              @click="switchTab('camera')"
            >
              <i class="bi bi-camera-video me-1" />Quét bằng Camera
            </button>
            <button
              type="button"
              class="btn btn-sm"
              :class="activeTab === 'upload' ? 'btn-success' : 'btn-outline-secondary'"
              @click="switchTab('upload')"
            >
              <i class="bi bi-image me-1" />Tải ảnh CCCD
            </button>
          </div>

          <div v-if="errorMessage" class="alert alert-danger py-2 px-3 small mb-3">
            <i class="bi bi-exclamation-circle me-1" />{{ errorMessage }}
          </div>

          <div v-show="activeTab === 'camera'" class="gt-camera-box">
            <div :id="READER_ID" class="gt-qr-reader" />
            <div v-if="cameraStarting" class="gt-camera-overlay">
              <span class="spinner-border spinner-border-sm text-success me-2" />Đang mở Camera...
            </div>
            <div v-else-if="!cameraRunning" class="gt-camera-overlay flex-column gap-2">
              <span class="small text-muted">Camera chưa hoạt động</span>
              <button type="button" class="btn btn-sm btn-outline-success" @click="startCamera">
                <i class="bi bi-arrow-clockwise me-1" />Thử mở lại Camera
              </button>
            </div>
          </div>

          <div v-if="activeTab === 'upload'" class="gt-upload-box">
            <input
              ref="fileInputRef"
              type="file"
              accept="image/*"
              class="d-none"
              @change="handleFileChange"
            />
            <i class="bi bi-cloud-arrow-up fs-1 text-success mb-2" />
            <p class="small fw-semibold mb-1">Chọn ảnh chụp mặt trước CCCD có mã QR</p>
            <p class="small text-muted mb-3">Hỗ trợ JPG, PNG, WEBP. Dữ liệu chỉ xử lý trực tiếp trên trình duyệt.</p>
            <button
              type="button"
              class="btn btn-success btn-sm"
              :disabled="scanningFile"
              @click="fileInputRef?.click()"
            >
              <span v-if="scanningFile" class="spinner-border spinner-border-sm me-1" />
              <i v-else class="bi bi-folder2-open me-1" />
              {{ scanningFile ? 'Đang đọc mã QR...' : 'Chọn ảnh từ thiết bị' }}
            </button>
          </div>
        </div>

        <div class="gt-scanner-footer">
          <button type="button" class="btn btn-sm btn-outline-secondary" @click="handleClose">Đóng</button>
        </div>
      </div>
    </div>
  </Teleport>
</template>

<style scoped>
.gt-scanner-backdrop {
  position: fixed;
  inset: 0;
  z-index: 1090;
  background: rgba(15, 23, 42, 0.6);
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 1rem;
}

.gt-scanner-dialog {
  width: 100%;
  max-width: 480px;
  background: #fff;
  border-radius: 0.75rem;
  box-shadow: 0 20px 50px rgba(15, 23, 42, 0.25);
  overflow: hidden;
  display: flex;
  flex-direction: column;
}

.gt-scanner-header {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 0.75rem;
  padding: 1rem 1.25rem;
  border-bottom: 1px solid #e2e8f0;
}

.gt-scanner-body {
  padding: 1rem 1.25rem;
}

.gt-camera-box {
  position: relative;
  min-height: 280px;
  background: #0f172a;
  border-radius: 0.5rem;
  overflow: hidden;
}

.gt-qr-reader {
  width: 100%;
}

.gt-camera-overlay {
  position: absolute;
  inset: 0;
  display: flex;
  align-items: center;
  justify-content: center;
  background: rgba(248, 250, 252, 0.92);
  color: #334155;
  font-size: 0.875rem;
}

.gt-upload-box {
  border: 2px dashed #cbd5e1;
  border-radius: 0.5rem;
  padding: 2rem 1.25rem;
  text-align: center;
  display: flex;
  flex-direction: column;
  align-items: center;
  background: #f8fafc;
}

.gt-scanner-footer {
  display: flex;
  justify-content: flex-end;
  padding: 0.75rem 1.25rem;
  border-top: 1px solid #e2e8f0;
  background: #f8fafc;
}
</style>
