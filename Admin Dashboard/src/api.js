const API_BASE_URL = (import.meta.env.VITE_API_BASE_URL || '/api').replace(/\/+$/, '')

export async function apiRequest(path, { auth = true, body, ...options } = {}) {
  const headers = new Headers(options.headers || {})
  headers.set('Accept', 'application/json')

  if (auth) {
    const token = localStorage.getItem('adminAccessToken')
    if (token) headers.set('Authorization', `Bearer ${token}`)
  }

  const isFormData = body instanceof FormData
  if (body !== undefined && !isFormData) headers.set('Content-Type', 'application/json')

  let response
  try {
    response = await fetch(`${API_BASE_URL}${path}`, {
      ...options,
      headers,
      body: body === undefined || isFormData ? body : JSON.stringify(body),
    })
  } catch {
    throw new Error('Unable to reach the API. Check that the backend is running.')
  }

  const payload = await response.json().catch(() => null)
  if (!response.ok) {
    if (response.status === 401 && auth) {
      window.dispatchEvent(new Event('admin-session-expired'))
    }
    throw new Error(payload?.message || `Request failed (${response.status}).`)
  }

  return payload
}

export function formatDate(value) {
  if (!value) return '—'
  return new Intl.DateTimeFormat(undefined, { dateStyle: 'medium' }).format(new Date(value))
}

export function formatDateTime(value) {
  if (!value) return '—'
  return new Intl.DateTimeFormat(undefined, { dateStyle: 'medium', timeStyle: 'short' }).format(new Date(value))
}
