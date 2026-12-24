const DEPLOYED_API_URL = 'https://medaris-app-aastu.onrender.com'
const configuredApiUrl = (import.meta.env.VITE_API_BASE_URL || '')
  .trim()
  .replace(/\/+$/, '')
  .replace(/\/api$/, '')
const isLocalApiUrl = /^(https?:\/\/)?(localhost|127\.0\.0\.1|10\.0\.2\.2)(:|\/|$)/i.test(configuredApiUrl)
const API_BASE_URL = configuredApiUrl && !isLocalApiUrl ? configuredApiUrl : DEPLOYED_API_URL
const SESSION_KEY = 'medaris-admin-session'

export function getAdminSession() {
  try {
    return JSON.parse(sessionStorage.getItem(SESSION_KEY) || 'null')
  } catch {
    return null
  }
}

export function saveAdminSession(session) {
  sessionStorage.setItem(SESSION_KEY, JSON.stringify(session))
}

export function clearAdminSession() {
  sessionStorage.removeItem(SESSION_KEY)
}

export async function apiRequest(path, { method = 'GET', body, formData = false } = {}) {
  const headers = { Accept: 'application/json' }
  const session = getAdminSession()
  if (session?.accessToken) headers.Authorization = `Bearer ${session.accessToken}`
  if (body !== undefined && !formData) headers['Content-Type'] = 'application/json'

  const controller = new AbortController()
  const timeout = window.setTimeout(() => controller.abort(), 15000)

  try {
    const response = await fetch(`${API_BASE_URL}${path}`, {
      method,
      headers,
      body: body === undefined ? undefined : formData ? body : JSON.stringify(body),
      signal: controller.signal,
    })
    const payload = await response.json().catch(() => ({}))

    if (!response.ok) {
      if (response.status === 401) {
        clearAdminSession()
        window.dispatchEvent(new Event('medaris-admin-session-expired'))
      }
      throw new Error(payload.message || `Request failed (${response.status}).`)
    }

    return payload
  } catch (error) {
    if (error.name === 'AbortError') throw new Error('The API request timed out. Check that the API is running.', { cause: error })
    if (error instanceof TypeError) throw new Error('Cannot reach the API. Check its address and that it is running.', { cause: error })
    throw error
  } finally {
    window.clearTimeout(timeout)
  }
}
