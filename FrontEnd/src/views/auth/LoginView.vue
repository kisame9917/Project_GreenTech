<script setup>
import { reactive, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { setAuthUser } from '../../utils/auth.js'

const router = useRouter()
const route = useRoute()

const form = reactive({
  tenDangNhap: '',
  matKhau: '',
})

const showPassword = ref(false)
const submitting = ref(false)
const errorMessage = ref('')

async function handleSubmit() {
  errorMessage.value = ''
  if (!form.tenDangNhap.trim() || !form.matKhau) {
    errorMessage.value = 'Vui lòng nhập đầy đủ tên đăng nhập và mật khẩu.'
    return
  }

  submitting.value = true
  try {
    const res = await fetch('/api/auth/login', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      credentials: 'include',
      body: JSON.stringify({
        tenDangNhap: form.tenDangNhap.trim(),
        matKhau: form.matKhau,
      }),
    })

    const data = await res.json().catch(() => ({}))
    if (!res.ok) {
      throw new Error(data.message || 'Đăng nhập thất bại. Vui lòng thử lại.')
    }

    setAuthUser(data)
    const redirect = typeof route.query.redirect === 'string' && route.query.redirect.startsWith('/')
      ? route.query.redirect
      : '/dashboard'
    router.replace(redirect)
  } catch (err) {
    form.matKhau = ''
    errorMessage.value = err.message || 'Không thể kết nối tới máy chủ.'
  } finally {
    submitting.value = false
  }
}
</script>

<template>
  <div class="gt-auth-shell">
    <div class="gt-auth-container">
      <!-- Left green brand showcase -->
      <aside class="gt-auth-brand">
        <div class="gt-brand-orb gt-brand-orb-1" />
        <div class="gt-brand-orb gt-brand-orb-2" />

        <div class="gt-brand-top">
          <div class="gt-brand-badge">
            <span class="gt-brand-icon"><i class="bi bi-leaf-fill" /></span>
            <span class="gt-brand-name">GreenTech <strong>ATS</strong></span>
          </div>

          <h2 class="gt-brand-headline">
            Quản lý tuyển dụng<br />
            <span>nhanh chóng &amp; minh bạch</span>
          </h2>
          <p class="gt-brand-desc">
            Nền tảng tập trung dữ liệu ứng viên, công nhân, dự án và đối tác nhà máy dành cho đội ngũ GreenTech.
          </p>

          <ul class="gt-brand-features">
            <li>
              <span class="gt-feat-ic"><i class="bi bi-people-fill" /></span>
              <span>Quản lý hồ sơ Ứng viên &amp; Công nhân tập trung</span>
            </li>
            <li>
              <span class="gt-feat-ic"><i class="bi bi-building-check" /></span>
              <span>Theo dõi tiến độ Dự án &amp; đối tác Nhà máy</span>
            </li>
          </ul>
        </div>

        <div class="gt-brand-foot">
          <i class="bi bi-check-circle-fill me-1" /> Hệ thống nội bộ GreenTech
        </div>
      </aside>

      <!-- Right login form -->
      <main class="gt-auth-panel">
        <div class="gt-auth-form-wrap">
          <div class="gt-mobile-brand d-lg-none mb-4">
            <span class="gt-mobile-icon"><i class="bi bi-leaf-fill" /></span>
            <span class="fw-bold fs-5 text-dark">GreenTech <span class="text-success">ATS</span></span>
          </div>

          <div class="mb-4">
            <span class="gt-kicker">Cổng nhân sự</span>
            <h1 class="gt-form-title">Đăng nhập hệ thống</h1>
            <p class="gt-form-sub">Nhập tài khoản được cấp để tiếp tục làm việc.</p>
          </div>

          <div
            v-if="errorMessage"
            class="gt-error-box mb-4"
            role="alert"
          >
            <i class="bi bi-exclamation-circle-fill flex-shrink-0" />
            <span>{{ errorMessage }}</span>
          </div>

          <form @submit.prevent="handleSubmit" novalidate>
            <div class="mb-3">
              <label for="login-username" class="gt-label">Tên đăng nhập</label>
              <div class="gt-input-wrap">
                <i class="bi bi-person gt-input-icon" />
                <input
                  id="login-username"
                  v-model="form.tenDangNhap"
                  type="text"
                  class="gt-input"
                  placeholder="Ví dụ: greentech"
                  autocomplete="username"
                  :disabled="submitting"
                  required
                />
              </div>
            </div>

            <div class="mb-4">
              <label for="login-password" class="gt-label">Mật khẩu</label>
              <div class="gt-input-wrap">
                <i class="bi bi-lock gt-input-icon" />
                <input
                  id="login-password"
                  v-model="form.matKhau"
                  :type="showPassword ? 'text' : 'password'"
                  class="gt-input gt-input-pass"
                  placeholder="Nhập mật khẩu của bạn"
                  autocomplete="current-password"
                  :disabled="submitting"
                  required
                />
                <button
                  type="button"
                  class="gt-eye-btn"
                  :title="showPassword ? 'Ẩn mật khẩu' : 'Hiện mật khẩu'"
                  @click="showPassword = !showPassword"
                >
                  <i class="bi" :class="showPassword ? 'bi-eye-slash' : 'bi-eye'" />
                </button>
              </div>
            </div>

            <button type="submit" class="gt-submit-btn" :disabled="submitting">
              <span v-if="submitting" class="spinner-border spinner-border-sm me-2" />
              <span>{{ submitting ? 'Đang xác thực...' : 'Đăng nhập' }}</span>
              <i v-if="!submitting" class="bi bi-arrow-right ms-2" />
            </button>
          </form>
        </div>
      </main>
    </div>
  </div>
</template>

<style scoped>
.gt-auth-shell {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 1.5rem;
  background:
    radial-gradient(circle at 12% 18%, rgba(22, 163, 74, 0.16), transparent 40%),
    radial-gradient(circle at 88% 82%, rgba(16, 185, 129, 0.18), transparent 42%),
    #f0fdf4;
}

.gt-auth-container {
  width: 100%;
  max-width: 960px;
  min-height: 560px;
  display: grid;
  grid-template-columns: 1.05fr 1fr;
  background: #ffffff;
  border-radius: 24px;
  overflow: hidden;
  box-shadow:
    0 24px 60px -18px rgba(6, 95, 70, 0.22),
    0 4px 16px -4px rgba(15, 23, 42, 0.06);
  border: 1px solid rgba(22, 163, 74, 0.14);
}

/* Left green panel */
.gt-auth-brand {
  position: relative;
  display: flex;
  flex-direction: column;
  justify-content: space-between;
  padding: 2.75rem 2.5rem;
  color: #ffffff;
  background: linear-gradient(155deg, #065f46 0%, #15803d 52%, #16a34a 100%);
  overflow: hidden;
}

.gt-brand-orb {
  position: absolute;
  border-radius: 50%;
  pointer-events: none;
}

.gt-brand-orb-1 {
  width: 260px;
  height: 260px;
  top: -80px;
  right: -70px;
  background: radial-gradient(circle, rgba(134, 239, 172, 0.28), transparent 70%);
}

.gt-brand-orb-2 {
  width: 220px;
  height: 220px;
  bottom: -90px;
  left: -60px;
  background: radial-gradient(circle, rgba(16, 185, 129, 0.32), transparent 70%);
}

.gt-brand-top,
.gt-brand-foot {
  position: relative;
  z-index: 1;
}

.gt-brand-badge {
  display: inline-flex;
  align-items: center;
  gap: 0.65rem;
  padding: 0.45rem 0.9rem 0.45rem 0.5rem;
  border-radius: 999px;
  background: rgba(255, 255, 255, 0.14);
  backdrop-filter: blur(8px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  margin-bottom: 2rem;
}

.gt-brand-icon {
  width: 32px;
  height: 32px;
  border-radius: 50%;
  background: #ffffff;
  color: #15803d;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  font-size: 1rem;
}

.gt-brand-name {
  font-size: 1rem;
  letter-spacing: 0.01em;
}

.gt-brand-headline {
  font-size: 1.85rem;
  font-weight: 700;
  line-height: 1.25;
  margin-bottom: 0.9rem;
}

.gt-brand-headline span {
  color: #bbf7d0;
}

.gt-brand-desc {
  font-size: 0.93rem;
  line-height: 1.6;
  color: rgba(255, 255, 255, 0.86);
  margin-bottom: 2rem;
}

.gt-brand-features {
  list-style: none;
  padding: 0;
  margin: 0;
  display: flex;
  flex-direction: column;
  gap: 0.85rem;
}

.gt-brand-features li {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  font-size: 0.9rem;
  color: rgba(255, 255, 255, 0.94);
}

.gt-feat-ic {
  width: 30px;
  height: 30px;
  border-radius: 8px;
  background: rgba(255, 255, 255, 0.15);
  display: inline-flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
  color: #dcfce7;
}

.gt-brand-foot {
  font-size: 0.82rem;
  color: rgba(220, 252, 231, 0.85);
  padding-top: 1.5rem;
  border-top: 1px solid rgba(255, 255, 255, 0.16);
}

/* Right form panel */
.gt-auth-panel {
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 2.75rem 2.5rem;
  background: #ffffff;
}

.gt-auth-form-wrap {
  width: 100%;
  max-width: 360px;
}

.gt-mobile-brand {
  display: flex;
  align-items: center;
  gap: 0.65rem;
}

.gt-mobile-icon {
  width: 38px;
  height: 38px;
  border-radius: 10px;
  background: linear-gradient(135deg, #15803d, #22c55e);
  color: #ffffff;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  font-size: 1.15rem;
}

.gt-kicker {
  display: inline-block;
  font-size: 0.75rem;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.08em;
  color: #15803d;
  background: #dcfce7;
  padding: 0.25rem 0.65rem;
  border-radius: 999px;
  margin-bottom: 0.7rem;
}

.gt-form-title {
  font-size: 1.6rem;
  font-weight: 700;
  color: #0f172a;
  margin-bottom: 0.35rem;
}

.gt-form-sub {
  font-size: 0.9rem;
  color: #64748b;
  margin-bottom: 0;
}

.gt-error-box {
  display: flex;
  align-items: center;
  gap: 0.6rem;
  padding: 0.75rem 0.95rem;
  border-radius: 12px;
  background: #fef2f2;
  border: 1px solid #fecaca;
  color: #b91c1c;
  font-size: 0.87rem;
}

.gt-label {
  display: block;
  font-size: 0.85rem;
  font-weight: 600;
  color: #334155;
  margin-bottom: 0.45rem;
}

.gt-input-wrap {
  position: relative;
  display: flex;
  align-items: center;
}

.gt-input-icon {
  position: absolute;
  left: 0.95rem;
  color: #16a34a;
  font-size: 1rem;
  pointer-events: none;
}

.gt-input {
  width: 100%;
  height: 46px;
  padding: 0.65rem 1rem 0.65rem 2.65rem;
  border: 1.5px solid #e2e8f0;
  border-radius: 12px;
  background: #f8fafc;
  color: #0f172a;
  font-size: 0.94rem;
  transition: border-color 0.2s ease, box-shadow 0.2s ease, background-color 0.2s ease;
}

.gt-input-pass {
  padding-right: 2.85rem;
}

.gt-input:focus {
  outline: none;
  background: #ffffff;
  border-color: #16a34a;
  box-shadow: 0 0 0 4px rgba(22, 163, 74, 0.14);
}

.gt-input:disabled {
  opacity: 0.65;
  cursor: not-allowed;
}

.gt-eye-btn {
  position: absolute;
  right: 0.5rem;
  width: 34px;
  height: 34px;
  border: none;
  background: transparent;
  color: #64748b;
  border-radius: 8px;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  transition: color 0.15s ease, background-color 0.15s ease;
}

.gt-eye-btn:hover {
  color: #15803d;
  background: #f0fdf4;
}

.gt-submit-btn {
  width: 100%;
  height: 48px;
  border: none;
  border-radius: 12px;
  background: linear-gradient(135deg, #15803d 0%, #16a34a 60%, #22c55e 100%);
  color: #ffffff;
  font-weight: 600;
  font-size: 0.96rem;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  box-shadow: 0 10px 22px -8px rgba(21, 128, 61, 0.55);
  transition: transform 0.15s ease, box-shadow 0.2s ease, filter 0.2s ease;
}

.gt-submit-btn:hover:not(:disabled) {
  transform: translateY(-1px);
  box-shadow: 0 14px 26px -8px rgba(21, 128, 61, 0.65);
  filter: brightness(1.03);
}

.gt-submit-btn:active:not(:disabled) {
  transform: translateY(0);
}

.gt-submit-btn:disabled {
  opacity: 0.7;
  cursor: not-allowed;
}

.gt-help-note {
  text-align: center;
  font-size: 0.82rem;
  color: #64748b;
}

@media (max-width: 991.98px) {
  .gt-auth-container {
    max-width: 440px;
    min-height: auto;
    grid-template-columns: 1fr;
  }

  .gt-auth-brand {
    display: none;
  }

  .gt-auth-panel {
    padding: 2.25rem 1.75rem;
  }
}
</style>
