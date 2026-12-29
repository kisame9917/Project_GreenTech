export function sanitizeDigits(value, maxLength) {
  const digits = String(value || '').replace(/\D/g, '')
  return maxLength ? digits.slice(0, maxLength) : digits
}

export function sanitizeName(value) {
  return String(value || '').normalize('NFC').replace(/[^\p{L}\s]/gu, '')
}

export function isValidName(value) {
  const s = String(value || '').normalize('NFC').trim()
  return s.length > 0 && /^[\p{L}\s]+$/u.test(s)
}

export function isValidCccd(value) {
  return /^\d{12}$/.test(String(value || '').trim())
}

export function isValidPhone(value) {
  return /^0\d{9}$/.test(String(value || '').trim())
}

export function isOlderThan15(dateStr) {
  if (!dateStr) return false
  const parts = String(dateStr).split('-').map(Number)
  if (parts.length !== 3 || parts.some(Number.isNaN)) return false
  const [year, month, day] = parts
  const birth = new Date(year, month - 1, day)
  if (birth.getFullYear() !== year || birth.getMonth() !== month - 1 || birth.getDate() !== day) {
    return false
  }
  const now = new Date()
  const cutoff = new Date(now.getFullYear() - 15, now.getMonth(), now.getDate())
  return birth < cutoff
}
