export function isValidCccd(value) {
  return /^\d{12}$/.test(String(value || '').trim())
}

export function isValidPhone(value) {
  return /^0\d{9}$/.test(String(value || '').trim())
}
