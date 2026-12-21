<script setup>
import { nextTick, onBeforeUnmount, ref, watch } from 'vue'
import { prepareZXingModule, readBarcodes } from 'zxing-wasm/reader'
import zxingReaderWasmUrl from 'zxing-wasm/reader/zxing_reader.wasm?url'
import { parseCccdQr } from '../utils/cccdParser.js'

const props = defineProps({
  open: { type: Boolean, default: false },
})

const emit = defineEmits(['close', 'scanned'])

const activeTab = ref('camera') // 'camera' | 'upload'
const cameraStarting = ref(false)
const cameraRunning = ref(false)
const scanningFile = ref(false)
const errorMessage = ref('')
const fileInputRef = ref(null)
const videoRef = ref(null)

// Hỗ trợ zoom trên thiết bị di động (đặc biệt hữu ích cho iPhone khi quét mã QR nhỏ trên CCCD)
const zoomSupported = ref(false)
const zoomMin = ref(1)
const zoomMax = ref(1)
const zoomStep = ref(0.1)
const zoomValue = ref(1)

let mediaStream = null
let activeVideoTrack = null
let scanTimerId = null
let isScanningFrame = false
let isHandlingResult = false
let offscreenCanvas = null
let offscreenCtx = null
let nativeDetector = null
let zxingReadyPromise = null

const ZXING_OPTIONS = {
  formats: ['QRCode'],
  tryHarder: true,
  tryRotate: true,
  tryInvert: true,
  tryDownscale: true,
  maxNumberOfSymbols: 1,
}

function ensureZxingReady() {
  if (!zxingReadyPromise) {
    zxingReadyPromise = Promise.resolve(
      prepareZXingModule({
        overrides: {
          locateFile: (path, prefix) => {
            if (path.endsWith('.wasm')) {
              return zxingReaderWasmUrl
            }
            return prefix + path
          },
        },
        fireImmediately: true,
      }),
    )
  }
  return zxingReadyPromise
}

function getNativeBarcodeDetector() {
  if (nativeDetector !== null) return nativeDetector
  if (typeof window !== 'undefined' && 'BarcodeDetector' in window) {
    try {
      nativeDetector = new window.BarcodeDetector({ formats: ['qr_code'] })
      return nativeDetector
    } catch {
      nativeDetector = false
      return false
    }
  }
  nativeDetector = false
  return false
}

function resetZoomState() {
  activeVideoTrack = null
  zoomSupported.value = false
  zoomMin.value = 1
  zoomMax.value = 1
  zoomStep.value = 0.1
  zoomValue.value = 1
}

async function applyZoom(val) {
  const clamped = Math.min(zoomMax.value, Math.max(zoomMin.value, Number(val) || 1))
  zoomValue.value = clamped
  if (!activeVideoTrack) return
  try {
    await activeVideoTrack.applyConstraints({ advanced: [{ zoom: clamped }] })
  } catch {
    // ignore unsupported zoom constraint errors
  }
}

async function setupCameraEnhancements(track) {
  resetZoomState()
  if (!track) return
  activeVideoTrack = track

  const capabilities = track.getCapabilities?.() || {}

  // Bật tự động lấy nét liên tục nếu thiết bị hỗ trợ
  if (Array.isArray(capabilities.focusMode) && capabilities.focusMode.includes('continuous')) {
    try {
      await track.applyConstraints({ advanced: [{ focusMode: 'continuous' }] })
    } catch {
      // ignore
    }
  }

  // Kích hoạt điều chỉnh zoom (giúp iPhone giữ khoảng cách lấy nét ~15-20cm mà QR vẫn to rõ)
  if (capabilities.zoom && typeof capabilities.zoom.max === 'number' && capabilities.zoom.max > capabilities.zoom.min) {
    zoomSupported.value = true
    zoomMin.value = capabilities.zoom.min ?? 1
    zoomMax.value = Math.min(capabilities.zoom.max, 5)
    zoomStep.value = capabilities.zoom.step || 0.1
    const settings = track.getSettings?.() || {}
    const initialZoom = typeof settings.zoom === 'number' ? settings.zoom : zoomMin.value
    zoomValue.value = initialZoom

    const isIos = /iPad|iPhone|iPod/.test(navigator.userAgent) ||
      (navigator.platform === 'MacIntel' && navigator.maxTouchPoints > 1)
    if (isIos && zoomMax.value >= 2 && initialZoom < 1.8) {
      await applyZoom(2)
    }
  }
}

function stopScanLoop() {
  if (scanTimerId !== null) {
    clearTimeout(scanTimerId)
    scanTimerId = null
  }
  isScanningFrame = false
}

async function stopScanner() {
  stopScanLoop()
  resetZoomState()

  if (mediaStream) {
    for (const track of mediaStream.getTracks()) {
      try {
        track.stop()
      } catch {
        // ignore
      }
    }
    mediaStream = null
  }

  if (videoRef.value) {
    videoRef.value.srcObject = null
  }

  cameraRunning.value = false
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

function ensureOffscreenCanvas(width, height) {
  if (!offscreenCanvas) {
    offscreenCanvas = document.createElement('canvas')
    offscreenCtx = offscreenCanvas.getContext('2d', { willReadFrequently: true })
  }
  if (offscreenCanvas.width !== width || offscreenCanvas.height !== height) {
    offscreenCanvas.width = width
    offscreenCanvas.height = height
  }
  return offscreenCtx
}

async function decodeVideoFrame(video) {
  const vw = video.videoWidth
  const vh = video.videoHeight
  if (!vw || !vh) return null

  // 1. Thử BarcodeDetector native trước (rất nhanh trên Chrome Android)
  const detector = getNativeBarcodeDetector()
  if (detector) {
    try {
      const barcodes = await detector.detect(video)
      const hit = barcodes?.find((b) => b?.rawValue)
      if (hit?.rawValue) return hit.rawValue
    } catch {
      // fallback sang zxing-wasm
    }
  }

  // 2. Giải mã bằng ZXing-C++ WebAssembly (cực nhạy cho mã QR CCCD dày trên iPhone/iOS Safari)
  await ensureZxingReady()

  // Cắt vùng trung tâm (hoặc toàn khung) tối đa 1080px để vừa nét vừa nhanh (~15ms/frame)
  const maxDim = 1080
  const scale = Math.min(1, maxDim / Math.max(vw, vh))
  const cw = Math.max(1, Math.round(vw * scale))
  const ch = Math.max(1, Math.round(vh * scale))
  const ctx = ensureOffscreenCanvas(cw, ch)
  if (!ctx) return null

  ctx.drawImage(video, 0, 0, vw, vh, 0, 0, cw, ch)
  const imageData = ctx.getImageData(0, 0, cw, ch)

  const results = await readBarcodes(imageData, ZXING_OPTIONS)
  const hit = results?.find((r) => r?.text)
  return hit?.text || null
}

function scheduleNextFrame() {
  if (!cameraRunning.value) return
  scanTimerId = setTimeout(async () => {
    scanTimerId = null
    if (!cameraRunning.value || isScanningFrame || isHandlingResult) {
      scheduleNextFrame()
      return
    }
    const video = videoRef.value
    if (!video || video.readyState < 2) {
      scheduleNextFrame()
      return
    }

    isScanningFrame = true
    try {
      const decodedText = await decodeVideoFrame(video)
      if (decodedText) {
        await handleDecodedText(decodedText)
      }
    } catch {
      // ignore per-frame decode errors
    } finally {
      isScanningFrame = false
      if (cameraRunning.value) {
        scheduleNextFrame()
      }
    }
  }, 120)
}

async function requestCameraStream() {
  if (!navigator.mediaDevices?.getUserMedia) {
    throw new Error('SecureContextRequired')
  }

  const attempts = [
    {
      video: {
        facingMode: { ideal: 'environment' },
        width: { ideal: 1920 },
        height: { ideal: 1080 },
      },
      audio: false,
    },
    {
      video: { facingMode: 'environment' },
      audio: false,
    },
    {
      video: true,
      audio: false,
    },
  ]

  let lastError = null
  for (const constraints of attempts) {
    try {
      return await navigator.mediaDevices.getUserMedia(constraints)
    } catch (err) {
      lastError = err
      const name = String(err?.name || '')
      if (name === 'NotAllowedError' || name === 'PermissionDeniedError' || name === 'NotFoundError') {
        throw err
      }
    }
  }
  throw lastError || new Error('Unable to open camera')
}

async function playVideoSafely(video) {
  video.muted = true
  video.playsInline = true
  video.setAttribute('playsinline', 'true')
  video.setAttribute('webkit-playsinline', 'true')

  try {
    await video.play()
  } catch (err) {
    // Trên iOS Safari, play() có thể báo AbortError nếu gọi trước khi metadata sẵn sàng
    await new Promise((resolve) => {
      if (video.readyState >= 1) {
        resolve()
        return
      }
      const onLoaded = () => {
        video.removeEventListener('loadedmetadata', onLoaded)
        resolve()
      }
      video.addEventListener('loadedmetadata', onLoaded, { once: true })
      setTimeout(resolve, 1500)
    })
    await video.play()
  }
}

async function startCamera() {
  errorMessage.value = ''
  cameraStarting.value = true
  await stopScanner()
  await nextTick()

  try {
    // Khởi tạo sẵn ZXing WebAssembly ở nền, không chặn video.play()
    ensureZxingReady().catch(() => {})
    const stream = await requestCameraStream()

    if (!props.open || activeTab.value !== 'camera') {
      for (const track of stream.getTracks()) track.stop()
      return
    }

    mediaStream = stream
    const video = videoRef.value
    if (!video) {
      for (const track of stream.getTracks()) track.stop()
      throw new Error('VideoElementNotReady')
    }

    video.srcObject = stream
    await playVideoSafely(video)

    cameraRunning.value = true
    const track = stream.getVideoTracks()[0]
    await setupCameraEnhancements(track)
    scheduleNextFrame()
  } catch (err) {
    const name = String(err?.name || '')
    const msg = String(err?.message || err || '')
    if (msg.includes('SecureContextRequired')) {
      errorMessage.value = 'Trình duyệt yêu cầu kết nối HTTPS để mở Camera. Vui lòng truy cập bằng HTTPS hoặc dùng tab Tải ảnh CCCD.'
    } else if (name === 'NotAllowedError' || name === 'PermissionDeniedError' || msg.includes('Permission')) {
      errorMessage.value = 'Trình duyệt chưa được cấp quyền truy cập Camera. Vui lòng cho phép quyền Camera hoặc chuyển sang tab Tải ảnh CCCD.'
    } else if (name === 'NotFoundError' || msg.includes('Requested device not found')) {
      errorMessage.value = 'Không tìm thấy Camera trên thiết bị này. Bạn có thể chuyển sang tab Tải ảnh CCCD.'
    } else {
      const detail = [name, msg].filter(Boolean).join(': ')
      errorMessage.value = `Không thể khởi động Camera (${detail || 'Unknown'}). Vui lòng thử lại hoặc dùng tab Tải ảnh CCCD.`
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

function loadImageFromFile(file) {
  return new Promise((resolve, reject) => {
    const url = URL.createObjectURL(file)
    const img = new Image()
    img.onload = () => {
      URL.revokeObjectURL(url)
      resolve(img)
    }
    img.onerror = (err) => {
      URL.revokeObjectURL(url)
      reject(err)
    }
    img.src = url
  })
}

function getCroppedImageData(img, sx, sy, sw, sh, maxDim = 1600) {
  const scale = Math.min(1, maxDim / Math.max(sw, sh))
  const cw = Math.max(1, Math.round(sw * scale))
  const ch = Math.max(1, Math.round(sh * scale))
  const ctx = ensureOffscreenCanvas(cw, ch)
  if (!ctx) return null
  ctx.drawImage(img, sx, sy, sw, sh, 0, 0, cw, ch)
  return ctx.getImageData(0, 0, cw, ch)
}

async function scanImageWithZxing(file) {
  await ensureZxingReady()

  // 1. Thử đọc trực tiếp Blob/File bằng ZXing-C++ WebAssembly
  try {
    const results = await readBarcodes(file, ZXING_OPTIONS)
    const hit = results?.find((r) => r?.text)
    if (hit?.text) return hit.text
  } catch {
    // tiếp tục thử cắt vùng
  }

  // 2. Fallback: thu gọn và cắt các góc ưu tiên góc trên bên phải (vị trí QR CCCD)
  const img = await loadImageFromFile(file)
  const w = img.naturalWidth || img.width
  const h = img.naturalHeight || img.height
  const regions = [
    [0, 0, w, h, 1800],
    [w * 0.45, 0, w * 0.55, h * 0.55, 1400],
    [0, 0, w * 0.55, h * 0.55, 1400],
    [w * 0.45, h * 0.45, w * 0.55, h * 0.55, 1400],
  ]

  for (const [sx, sy, sw, sh, maxDim] of regions) {
    try {
      const imageData = getCroppedImageData(img, sx, sy, sw, sh, maxDim)
      if (!imageData) continue
      const results = await readBarcodes(imageData, ZXING_OPTIONS)
      const hit = results?.find((r) => r?.text)
      if (hit?.text) return hit.text
    } catch {
      // thử vùng tiếp theo
    }
  }

  throw new Error('Không tìm thấy mã QR trong ảnh.')
}

async function handleFileChange(event) {
  const file = event.target.files?.[0]
  if (!file) return

  errorMessage.value = ''
  scanningFile.value = true
  try {
    await stopScanner()
    await nextTick()
    const decodedText = await scanImageWithZxing(file)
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

          <div v-show="activeTab === 'camera'">
            <div class="gt-camera-box">
              <video
                ref="videoRef"
                class="gt-camera-video"
                autoplay
                muted
                playsinline
              />
              <div v-if="cameraRunning" class="gt-scan-reticle" aria-hidden="true">
                <div class="gt-scan-frame" />
              </div>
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

            <div v-if="cameraRunning && zoomSupported" class="d-flex align-items-center gap-2 mt-2">
              <span class="small text-muted text-nowrap">
                <i class="bi bi-zoom-in me-1" />Zoom {{ zoomValue.toFixed(1) }}x
              </span>
              <input
                type="range"
                class="form-range flex-grow-1"
                :min="zoomMin"
                :max="zoomMax"
                :step="zoomStep"
                :value="zoomValue"
                @input="applyZoom($event.target.value)"
              />
            </div>
            <p v-if="cameraRunning" class="small text-muted mt-2 mb-0">
              Mẹo: Giữ CCCD cách camera khoảng 15–20cm để camera lấy nét rõ mã QR.
            </p>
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
  width: 100%;
  aspect-ratio: 4 / 3;
  min-height: 280px;
  background: #0f172a;
  border-radius: 0.5rem;
  overflow: hidden;
}

.gt-camera-video {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
}

.gt-scan-reticle {
  position: absolute;
  inset: 0;
  display: flex;
  align-items: center;
  justify-content: center;
  pointer-events: none;
}

.gt-scan-frame {
  width: 68%;
  max-width: 240px;
  aspect-ratio: 1 / 1;
  border: 2px solid rgba(34, 197, 94, 0.9);
  border-radius: 0.75rem;
  box-shadow: 0 0 0 9999px rgba(15, 23, 42, 0.35);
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
