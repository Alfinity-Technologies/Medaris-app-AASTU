import { useEffect, useState } from 'react'
import './App.css'
import './Dashboard.css'
import { apiRequest, formatDate, formatDateTime } from './api'

function EyeIcon({ hidden }) {
  return (
    <svg viewBox="0 0 24 24" aria-hidden="true">
      <path d="M2.5 12s3.5-5.5 9.5-5.5 9.5 5.5 9.5 5.5-3.5 5.5-9.5 5.5S2.5 12 2.5 12Z" />
      <circle cx="12" cy="12" r="2.5" />
      {hidden && <path d="M4 20 20 4" />}
    </svg>
  )
}

function BrandMark() {
  return (
    <div className="brand-mark" aria-hidden="true">
      la
    </div>
  )
}

function PasswordField({ id, label, placeholder, compact, value, onChange }) {
  const [visible, setVisible] = useState(false)

  return (
    <label className="field password-field" htmlFor={id}>
      <span className="field-label">{label}</span>
      <div className="input-wrap">
        <input
          id={id}
          type={visible ? 'text' : 'password'}
          placeholder={placeholder}
          className={compact ? 'compact-input' : ''}
          value={value}
          onChange={onChange}
        />
        <button
          type="button"
          className="eye-button"
          onClick={() => setVisible((value) => !value)}
          aria-label={visible ? `Hide ${label.toLowerCase()}` : `Show ${label.toLowerCase()}`}
        >
          <EyeIcon hidden={!visible} />
        </button>
      </div>
    </label>
  )
}

function AuthCard({ error, loading, onLogin }) {
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')

  return (
    <div className="card-shell">
      <main className="auth-card">
        <BrandMark />
        <h1>Admin Portal Sign In</h1>
        <p className="subtitle">Enter your admin email and credentials to manage campus portals.</p>

        <form onSubmit={(event) => {
          event.preventDefault()
          onLogin({ email, password })
        }}>
          <label className="field" htmlFor="email">
            <span className="field-label">Email address</span>
            <input
              id="email"
              type="email"
              placeholder="admin@medersa.edu"
              autoComplete="username"
              required
              value={email}
              onChange={(event) => setEmail(event.target.value)}
            />
          </label>

          <PasswordField
            id="password"
            label="Password"
            placeholder="••••••••"
            value={password}
            onChange={(event) => setPassword(event.target.value)}
          />

          {error && <p className="auth-error" role="alert">{error}</p>}
          <button className="primary-button" type="submit" disabled={loading}>
            {loading ? 'Signing in…' : 'Sign in to Dashboard'}
          </button>
        </form>

        <p className="account-link">
          Administrator accounts are provisioned by the system owner.
        </p>
      </main>

      <p className="security-note">
        <span aria-hidden="true">ⓘ</span> Secure access · Campus Medersa Administration
      </p>
    </div>
  )
}

const iconPaths = {
  grid: 'M3 3h7v7H3V3Zm11 0h7v7h-7V3ZM3 14h7v7H3v-7Zm11 0h7v7h-7v-7Z',
  megaphone: 'M3 11v2h3l10 4V7L6 11H3Zm3 4v5h3v-3m7-9h3v8h-3',
  book: 'M4 5h6a3 3 0 0 1 3 3v11H7a3 3 0 0 0-3-3V5Zm16 0h-4a3 3 0 0 0-3 3v11h4a3 3 0 0 1 3-3V5Z',
  calendar: 'M5 3v3m14-3v3M3 8h18M5 21h14a2 2 0 0 0 2-2V6H3v13a2 2 0 0 0 2 2Zm3-8h3v3H8v-3Z',
  shield: 'M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10Zm-3-10 2 2 4-4',
  question: 'M9.5 9a2.5 2.5 0 1 1 4 2c-1.5 1-1.5 2-1.5 2m0 4h.01M12 22a10 10 0 1 0 0-20 10 10 0 0 0 0 20Z',
  logout: 'M10 17l5-5-5-5m5 5H3m11 9h7V3h-7',
  search: 'M21 21l-4.35-4.35M19 11a8 8 0 1 1-16 0 8 8 0 0 1 16 0Z',
  plus: 'M12 5v14M5 12h14',
  clock: 'M12 22a10 10 0 1 0 0-20 10 10 0 0 0 0 20Zm0-16v6l4 2',
  chevron: 'M9 18l6-6-6-6',
  caretDown: 'M6 9l6 6 6-6',
  edit: 'M12 20h9M16.5 3.5a2.12 2.12 0 0 1 3 3L7 19l-4 1 1-4 12.5-12.5Z',
  trash: 'M3 6h18M8 6V4h8v2M19 6l-1 14H6L5 6m5 4v6m4-6v6',
  link: 'M10 13a5 5 0 0 0 7 0l3-3a5 5 0 0 0-7-7l-1.5 1.5M14 11a5 5 0 0 0-7 0l-3 3a5 5 0 0 0 7 7l1.5-1.5',
  list: 'M8 6h13M8 12h13M8 18h13M3 6h.01M3 12h.01M3 18h.01',
  music: 'M9 18V5l12-2v13M9 18a3 3 0 1 1-6 0 3 3 0 0 1 6 0Zm12-2a3 3 0 1 1-6 0 3 3 0 0 1 6 0Z',
  file: 'M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8l-6-6Zm0 0v6h6',
  x: 'M18 6 6 18M6 6l12 12',
  check: 'M20 6 9 17l-5-5',
  pin: 'M12 21s7-6.2 7-11a7 7 0 1 0-14 0c0 4.8 7 11 7 11Zm0-8.5a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5Z',
  circleX: 'M12 22a10 10 0 1 0 0-20 10 10 0 0 0 0 20Zm3-13-6 6m0-6 6 6',
  upload: 'M12 16V4m0 0-5 5m5-5 5 5M4 20h16',
  lock: 'M6 11h12a1 1 0 0 1 1 1v9H5v-9a1 1 0 0 1 1-1Zm2 0V7a4 4 0 0 1 8 0v4',
  arrowUpRight: 'M7 17 17 7M8 7h9v9',
  circleCheck: 'M12 22a10 10 0 1 0 0-20 10 10 0 0 0 0 20Zm-5-10 3 3 6-6',
}

function Icon({ name, size = 18 }) {
  return (
    <svg className="dash-icon" width={size} height={size} viewBox="0 0 24 24" aria-hidden="true">
      <path d={iconPaths[name]} />
    </svg>
  )
}

function Sidebar({ activePath, onNavigate, onLogout }) {
  const items = [
    ['grid', 'Overview Dashboard', '/dashboard'],
    ['megaphone', 'Announce Manager', '/announcements'],
    ['book', 'Kitabs & Media', '/kitabs'],
    ['calendar', 'Events Manager', '/events'],
    ['shield', 'Profile & Security', '/profile'],
  ]

  return (
    <aside className="dashboard-sidebar">
      <div className="sidebar-brand">
        <div className="sidebar-logo">la</div>
        <div>
          <strong>Medresa Admin</strong>
          <span>CAMPUS MANAGEMENT</span>
        </div>
      </div>

      <p className="sidebar-label">WORKSPACE</p>
      <nav className="sidebar-nav" aria-label="Admin navigation">
        {items.map(([icon, label, path]) => (
          <button
            className={activePath === path ? 'active' : ''}
            type="button"
            key={label}
            onClick={path ? () => onNavigate(path) : undefined}
          >
            <Icon name={icon} size={17} />
            <span>{label}</span>
          </button>
        ))}
      </nav>

      <div className="sidebar-help">
        <div className="help-title"><Icon name="question" size={16} /> <span>Need a little guidance?</span></div>
        <p>Find answers in the admin handbook.</p>
        <button type="button">Open help center <Icon name="chevron" size={13} /></button>
      </div>

      <button className="logout-button" type="button" onClick={onLogout}>
        <Icon name="logout" size={16} />
        <span>Log Out</span>
      </button>

      <div className="sidebar-footer">Campus Medresa &nbsp;/&nbsp; Admin v1.0</div>
    </aside>
  )
}

function DashboardHeader({ section, admin }) {
  return (
    <header className="dashboard-header">
      <div className="breadcrumb">Home <span>/</span> {section}</div>
      <div className="header-actions">
        <label className="search-box">
          <Icon name="search" size={15} />
          <input placeholder="Search portal..." aria-label="Search portal" />
          <kbd>⌘ K</kbd>
        </label>
        <button className="profile-button" type="button">
          <span className="profile-avatar">AU</span>
          <span>{admin?.name || 'Administrator'}</span>
          <span className="profile-caret">⌄</span>
        </button>
      </div>
    </header>
  )
}

function Dashboard({ onNavigate, onLogout, admin }) {
  const [overview, setOverview] = useState({ kitabs: [], announcements: [], events: [] })
  const [error, setError] = useState('')

  useEffect(() => {
    let active = true
    Promise.all([
      apiRequest('/kitabs/admin/all?limit=100'),
      apiRequest('/admin/announcements?limit=100'),
      apiRequest('/events/admin/all?limit=100'),
    ]).then(([kitabs, announcements, events]) => {
      if (!active) return
      setOverview({
        kitabs: kitabs.data || [],
        announcements: announcements.data || [],
        events: events.data || [],
      })
      setError('')
    }).catch((requestError) => {
      if (active) setError(requestError.message)
    })
    return () => { active = false }
  }, [])

  const publishedKitabs = overview.kitabs.filter((item) => item.publicationStatus === 'PUBLISHED')
  const publishedAnnouncements = overview.announcements.filter((item) => item.publicationStatus === 'PUBLISHED')
  const upcomingEvents = overview.events.filter((item) =>
    item.publicationStatus === 'PUBLISHED' && new Date(item.startsAt) >= new Date())
  const stats = [
    ['clock', 'Published Kitabs', String(publishedKitabs.length), 'Kitabs online', 'PDF & audio materials'],
    ['megaphone', 'Published Announcements', String(publishedAnnouncements.length), 'Active announcements', 'From the API'],
    ['calendar', 'Upcoming Events', String(upcomingEvents.length), 'Events scheduled', 'Published events'],
  ]
  const activities = [
    ...overview.announcements.map((item) => ({
      action: item.title,
      section: 'Announcements',
      status: item.publicationStatus,
      date: item.updatedAt,
    })),
    ...overview.kitabs.map((item) => ({
      action: item.title,
      section: 'Kitabs & Media',
      status: item.publicationStatus,
      date: item.updatedAt,
    })),
    ...overview.events.map((item) => ({
      action: item.title,
      section: 'Events Manager',
      status: item.publicationStatus,
      date: item.updatedAt,
    })),
  ].sort((a, b) => new Date(b.date) - new Date(a.date)).slice(0, 5)

  return (
    <main className="dashboard-shell">
      <Sidebar activePath="/dashboard" onNavigate={onNavigate} onLogout={onLogout} />
      <section className="dashboard-content">
        <DashboardHeader section="Dashboard Overview" admin={admin} />

        <div className="dashboard-main">
          <div className="welcome-row">
            <div>
              <h1>Assalamu alaikum, {admin?.name || 'Admin'}</h1>
              <p>Manage announcements, digital kitabs, audio tracks, and campus events.</p>
            </div>
            <div className="date-chip"><Icon name="calendar" size={15} /> {formatDate(new Date())}</div>
          </div>

          {error && <p className="api-feedback error" role="alert">{error}</p>}
          <div className="stat-grid">
            {stats.map(([icon, label, value, line, note]) => (
              <article className="stat-card" key={label}>
                <div className="stat-heading"><span>{label}</span><Icon name={icon} size={17} /></div>
                <div className="stat-value">{value} <span>{line}</span></div>
                <div className="stat-note"><span>◉</span> {note}</div>
              </article>
            ))}
          </div>

          <div className="quick-actions">
            <button type="button" onClick={() => onNavigate('/announcements')}><span className="action-plus"><Icon name="plus" size={16} /></span><span>Post Announcement</span><Icon name="arrowUpRight" size={15} /></button>
            <button type="button" onClick={() => onNavigate('/kitabs')}><span className="action-plus"><Icon name="plus" size={16} /></span><span>Upload New Kitab</span><Icon name="arrowUpRight" size={15} /></button>
            <button type="button" onClick={() => onNavigate('/events')}><span className="action-plus"><Icon name="plus" size={16} /></span><span>Create Event</span><Icon name="arrowUpRight" size={15} /></button>
          </div>

          <section className="activity-card">
            <div className="activity-heading">
              <h2>Recently Updated Content</h2>
              <button type="button">Latest records from the API</button>
            </div>
            <div className="table-wrap">
              <table>
                <thead><tr><th>Action Type</th><th>Admin User</th><th>Target Module</th><th>Timestamp</th><th>Status</th></tr></thead>
                <tbody>
                  {activities.map((item) => (
                    <tr key={`${item.section}-${item.action}`}><td>{item.action}</td><td>{admin?.name || admin?.email}</td><td>{item.section}</td><td>{formatDateTime(item.date)}</td><td><span className="status-pill">{item.status}</span></td></tr>
                  ))}
                  {!activities.length && <tr><td colSpan="5">No content has been added yet.</td></tr>}
                </tbody>
              </table>
            </div>
            <div className="table-footer"><span>Showing {activities.length} of {overview.announcements.length + overview.kitabs.length + overview.events.length} records</span><div><button type="button" aria-label="Previous page">‹</button><strong>1</strong><button type="button" aria-label="Next page">›</button></div></div>
          </section>
        </div>

        <footer className="dashboard-footer">
          <span><i><Icon name="circleCheck" size={12} /></i> Connected to the API.</span>
          <span>Data refreshed when this page opened</span>
        </footer>
      </section>
    </main>
  )
}

const audienceOptions = ['All Students', 'Qirat Program Only']

function AnnounceManager({ onNavigate, onLogout, admin }) {
  const [title, setTitle] = useState('')
  const [audience, setAudience] = useState(audienceOptions[0])
  const [body, setBody] = useState('')
  const [announcements, setAnnouncements] = useState([])
  const [editingId, setEditingId] = useState(null)
  const [feedback, setFeedback] = useState({ error: '', success: '' })
  const [busy, setBusy] = useState(false)

  async function loadAnnouncements() {
    const result = await apiRequest('/admin/announcements?page=1&limit=100')
    setAnnouncements(result.data || [])
  }

  useEffect(() => {
    Promise.resolve().then(loadAnnouncements).catch((error) => setFeedback({ error: error.message, success: '' }))
  }, [])

  function resetForm() {
    setTitle('')
    setAudience(audienceOptions[0])
    setBody('')
    setEditingId(null)
  }

  async function saveAnnouncement(publish) {
    setBusy(true)
    setFeedback({ error: '', success: '' })
    try {
      const payload = { title, body, category: audience }
      const result = editingId
        ? await apiRequest(`/announcements/${editingId}`, { method: 'PATCH', body: payload })
        : await apiRequest('/announcements', { method: 'POST', body: payload })
      if (publish && result.data.publicationStatus !== 'PUBLISHED') {
        await apiRequest(`/announcements/${result.data.id}/publish`, { method: 'POST' })
      }
      resetForm()
      await loadAnnouncements()
      setFeedback({ error: '', success: publish ? 'Announcement published.' : 'Draft saved.' })
    } catch (error) {
      setFeedback({ error: error.message, success: '' })
    } finally {
      setBusy(false)
    }
  }

  async function archiveAnnouncement(id) {
    if (!window.confirm('Archive this announcement?')) return
    try {
      await apiRequest(`/announcements/${id}`, { method: 'DELETE' })
      await loadAnnouncements()
      setFeedback({ error: '', success: 'Announcement archived.' })
    } catch (error) {
      setFeedback({ error: error.message, success: '' })
    }
  }

  function editAnnouncement(item) {
    setEditingId(item.id)
    setTitle(item.title)
    setAudience(item.category)
    setBody(item.body)
    window.scrollTo({ top: 0, behavior: 'smooth' })
  }

  return (
    <main className="dashboard-shell">
      <Sidebar activePath="/announcements" onNavigate={onNavigate} onLogout={onLogout} />
      <section className="dashboard-content">
        <DashboardHeader section="Announce Manager" admin={admin} />

        <div className="dashboard-main announce-main">
          <div className="announce-heading">
            <div>
              <h1>Qirat Announcements</h1>
              <p>Keep students informed with timely program updates.</p>
            </div>
            <button className="announce-create" type="button" onClick={resetForm}>
              <Icon name="plus" size={15} /> Create New Announcement
            </button>
          </div>

          {feedback.error && <p className="api-feedback error" role="alert">{feedback.error}</p>}
          {feedback.success && <p className="api-feedback success" role="status">{feedback.success}</p>}
          <section className="announce-card">
            <div className="announce-form-grid">
              <label className="announce-field">
                <span>Announcement Title</span>
                <input
                  value={title}
                  onChange={(event) => setTitle(event.target.value)}
                  placeholder="Lesson 03 PDF and audio are now available"
                />
              </label>
              <label className="announce-field">
                <span>Target Audience</span>
                <select value={audience} onChange={(event) => setAudience(event.target.value)}>
                  {audienceOptions.map((option) => (
                    <option key={option} value={option}>{option}</option>
                  ))}
                </select>
                <small>This value is stored as the announcement category.</small>
              </label>
            </div>

            <label className="announce-field announce-body-field">
              <span>Announcement Body</span>
              <div className="editor">
                <div className="editor-toolbar" role="toolbar" aria-label="Formatting options">
                  <button type="button" className="tool-bold" aria-label="Bold">B</button>
                  <button type="button" className="tool-italic" aria-label="Italic">I</button>
                  <button type="button" className="tool-underline" aria-label="Underline">U</button>
                  <button type="button" aria-label="Numbered list"><Icon name="list" size={13} /></button>
                  <button type="button" aria-label="Bullet list"><Icon name="list" size={13} /></button>
                  <button type="button" aria-label="Insert link"><Icon name="link" size={13} /></button>
                  <span className="editor-format">Paragraph <Icon name="caretDown" size={11} /></span>
                </div>
                <textarea
                  value={body}
                  onChange={(event) => setBody(event.target.value)}
                  placeholder="Tuesday class moved to Room B-204. Lesson 03 PDF and audio are now available in Kitabs & Media. Please review the material before our next session."
                />
              </div>
            </label>

            <div className="announce-actions">
              <button className="announce-publish" type="button" disabled={busy} onClick={() => saveAnnouncement(true)}>
                {busy ? 'Saving…' : 'Publish Announcement'}
              </button>
              <button className="announce-draft" type="button" disabled={busy} onClick={() => saveAnnouncement(false)}>
                Save as Draft
              </button>
              <span className="announce-note">Visible to your selected audience after publishing</span>
            </div>
          </section>

          <section className="announce-list-card">
            <div className="announce-list-heading">
              <h2>Existing Announcements</h2>
              <span>{announcements.filter((item) => item.publicationStatus === 'PUBLISHED').length} published · {announcements.filter((item) => item.publicationStatus === 'DRAFT').length} drafts</span>
            </div>
            <div className="table-wrap">
              <table>
                <thead>
                  <tr>
                    <th>Announcement Title</th>
                    <th>Target Audience</th>
                    <th>Date Posted</th>
                    <th>Status</th>
                    <th>Actions</th>
                  </tr>
                </thead>
                <tbody>
                  {announcements.map((item) => (
                    <tr key={item.id}>
                      <td>{item.title}</td>
                      <td>{item.category}</td>
                      <td>{formatDate(item.publishedAt || item.updatedAt)}</td>
                      <td>
                        <span className={`status-pill ${item.publicationStatus.toLowerCase()}`}>{item.publicationStatus}</span>
                      </td>
                      <td>
                        <div className="row-actions">
                          {item.publicationStatus !== 'ARCHIVED' && <button type="button" aria-label={`Edit ${item.title}`} onClick={() => editAnnouncement(item)}><Icon name="edit" size={13} /></button>}
                          {item.publicationStatus === 'DRAFT' && <button type="button" disabled={busy} onClick={() => apiRequest(`/announcements/${item.id}/publish`, { method: 'POST' }).then(loadAnnouncements).catch((error) => setFeedback({ error: error.message, success: '' }))}>Publish</button>}
                          {item.publicationStatus !== 'ARCHIVED' && <button type="button" className="danger" aria-label={`Archive ${item.title}`} onClick={() => archiveAnnouncement(item.id)}><Icon name="trash" size={13} /></button>}
                        </div>
                      </td>
                    </tr>
                  ))}
                  {!announcements.length && <tr><td colSpan="5">No announcements found.</td></tr>}
                </tbody>
              </table>
            </div>
            <div className="announce-table-footer">
              <span>Showing {announcements.length} announcements</span>
              <div>
                <button type="button" aria-label="Previous page">‹</button>
                <strong>1</strong>
                <button type="button" aria-label="Next page">›</button>
              </div>
            </div>
          </section>
        </div>
      </section>
    </main>
  )
}

function KitabsMedia({ onNavigate, onLogout, admin }) {
  const [kitabName, setKitabName] = useState('')
  const [description, setDescription] = useState('')
  const [pdfFile, setPdfFile] = useState(null)
  const [lessons, setLessons] = useState([{ title: 'Lesson 01', file: null }])
  const [kitabs, setKitabs] = useState([])
  const [feedback, setFeedback] = useState({ error: '', success: '' })
  const [busy, setBusy] = useState(false)

  async function loadKitabs() {
    const result = await apiRequest('/kitabs/admin/all?page=1&limit=100')
    setKitabs(result.data || [])
  }

  useEffect(() => {
    Promise.resolve().then(loadKitabs).catch((error) => setFeedback({ error: error.message, success: '' }))
  }, [])

  function addLesson() {
    const number = String(lessons.length + 1).padStart(2, '0')
    setLessons((list) => [...list, { title: `Lesson ${number}`, file: null }])
  }

  function chooseLessonFile(index, file) {
    if (file) setLessons((list) => list.map((lesson, position) => (
      position === index ? { ...lesson, file } : lesson
    )))
  }

  async function uploadFile(kitabId, role, file, trackNumber, publish) {
    const formData = new FormData()
    formData.append('file', file)
    if (publish) formData.append('publicationStatus', 'PUBLISHED')
    if (trackNumber) formData.append('trackNumber', String(trackNumber))
    await apiRequest(`/material-files/${kitabId}/${role}`, { method: 'POST', body: formData })
  }

  async function createKitab(publish) {
    if (!kitabName.trim()) {
      setFeedback({ error: 'Kitab name is required.', success: '' })
      return
    }
    if (pdfFile && (pdfFile.type !== 'application/pdf' || pdfFile.size > 25 * 1024 * 1024)) {
      setFeedback({ error: 'Choose a PDF no larger than 25 MB.', success: '' })
      return
    }
    setBusy(true)
    setFeedback({ error: '', success: '' })
    try {
      const created = await apiRequest('/kitabs', {
        method: 'POST',
        body: { title: kitabName.trim(), description: description.trim(), publicationStatus: 'DRAFT' },
      })
      if (pdfFile) await uploadFile(created.data.id, 'PDF', pdfFile, null, publish)
      for (const [index, lesson] of lessons.entries()) {
        if (lesson.file) await uploadFile(created.data.id, 'AUDIO', lesson.file, index + 1, publish)
      }
      if (publish) {
        await apiRequest(`/kitabs/${created.data.id}`, {
          method: 'PATCH',
          body: { publicationStatus: 'PUBLISHED' },
        })
      }
      setKitabName('')
      setDescription('')
      setPdfFile(null)
      setLessons([{ title: 'Lesson 01', file: null }])
      await loadKitabs()
      setFeedback({ error: '', success: publish ? 'Kitab and selected files published.' : 'Kitab and selected files saved as drafts.' })
    } catch (error) {
      await loadKitabs().catch(() => {})
      setFeedback({ error: error.message, success: '' })
    } finally {
      setBusy(false)
    }
  }

  async function archiveKitab(kitab) {
    if (!window.confirm(`Archive “${kitab.title}”?`)) return
    try {
      await apiRequest(`/kitabs/${kitab.id}`, { method: 'DELETE' })
      await loadKitabs()
      setFeedback({ error: '', success: 'Kitab archived.' })
    } catch (error) {
      setFeedback({ error: error.message, success: '' })
    }
  }

  return (
    <main className="dashboard-shell">
      <Sidebar activePath="/kitabs" onNavigate={onNavigate} onLogout={onLogout} />
      <section className="dashboard-content">
        <DashboardHeader section="Kitabs & Media" admin={admin} />

        <div className="dashboard-main kitabs-main">
          <div className="announce-heading">
            <div>
              <h1>Kitab Repository & Media Management</h1>
              <p>Organize digital texts and their companion lesson recordings.</p>
            </div>
          </div>

          {feedback.error && <p className="api-feedback error" role="alert">{feedback.error}</p>}
          {feedback.success && <p className="api-feedback success" role="status">{feedback.success}</p>}
          <section className="announce-card kitab-form-card">
            <div className="kitab-form-grid">
              <div className="kitab-form-left">
                <label className="announce-field">
                  <span>Kitab Name</span>
                  <input value={kitabName} onChange={(event) => setKitabName(event.target.value)} />
                </label>
                <label className="announce-field">
                  <span>Kitab Description</span>
                  <input value={description} onChange={(event) => setDescription(event.target.value)} />
                </label>

                <div className="pdf-dropzone">
                  <span className="pdf-icon"><Icon name="file" size={18} /></span>
                  <div className="pdf-info">
                    <strong>Upload Kitab PDF (Max 25 MB)</strong>
                    <p>Choose an optional PDF to upload with this kitab</p>
                    {pdfFile && <small><Icon name="check" size={11} /> {pdfFile.name} · {(pdfFile.size / (1024 * 1024)).toFixed(1)} MB</small>}
                  </div>
                  <label className="choose-button">
                    Choose PDF
                    <input type="file" accept="application/pdf" onChange={(event) => setPdfFile(event.target.files[0] || null)} />
                  </label>
                </div>

                <div className="announce-actions">
                  <button className="announce-draft kitab-save" type="button" disabled={busy} onClick={() => createKitab(false)}>
                    Save Draft
                  </button>
                  <button className="announce-publish kitab-save" type="button" disabled={busy} onClick={() => createKitab(true)}>
                    {busy ? 'Saving…' : 'Save and Publish Kitab'}
                  </button>
                </div>
              </div>

              <div className="kitab-form-right">
                <div className="tracks-heading">
                  <strong>Lesson audio tracks</strong>
                  <span>{lessons.filter((lesson) => lesson.file).length} files selected</span>
                </div>
                <p className="tracks-note">Attach audio tracks; the order determines track numbers.</p>

                <div className="lesson-list">
                  {lessons.map((lesson, index) => (
                    <div className="lesson-row" key={`${lesson.title}-${index}`}>
                      <span className="lesson-icon"><Icon name="music" size={14} /></span>
                      <div className="lesson-info">
                        <strong>{lesson.title}</strong>
                        <span>{lesson.file?.name || 'No file selected'}</span>
                      </div>
                      <div className="lesson-meta">
                        <span>{lesson.file ? `${(lesson.file.size / (1024 * 1024)).toFixed(1)} MB` : '—'}</span>
                      </div>
                      <label className="lesson-choose">
                        Choose audio
                        <input type="file" accept="audio/*" onChange={(event) => chooseLessonFile(index, event.target.files[0])} />
                      </label>
                      {lessons.length > 1 && <button className="lesson-remove" type="button" aria-label={`Remove ${lesson.title}`} onClick={() => setLessons((list) => list.filter((_, position) => position !== index))}><Icon name="x" size={12} /></button>}
                    </div>
                  ))}
                </div>

                <button className="add-lesson" type="button" onClick={addLesson}>
                  <Icon name="plus" size={12} /> Add another lesson
                </button>
              </div>
            </div>
          </section>

          <section className="announce-list-card">
            <div className="announce-list-heading">
              <h2>Kitabs</h2>
              <span>{kitabs.length} records</span>
            </div>
            <div className="table-wrap">
              <table>
                <thead><tr><th>Kitab Title</th><th>Status</th><th>Files</th><th>Updated</th><th>Actions</th></tr></thead>
                <tbody>
                  {kitabs.map((kitab) => {
                    const files = kitab.materialFiles || []
                    const pdf = files.find((file) => file.fileRole === 'PDF')
                    const audioCount = files.filter((file) => file.fileRole === 'AUDIO').length
                    return (
                      <tr key={kitab.id}>
                        <td>{kitab.title}</td>
                        <td><span className={`status-pill ${kitab.publicationStatus.toLowerCase()}`}>{kitab.publicationStatus}</span></td>
                        <td>{pdf ? `${pdf.fileName} · ${(Number(pdf.fileSizeBytes) / (1024 * 1024)).toFixed(1)} MB` : 'No PDF'} · {audioCount} audio</td>
                        <td>{formatDate(kitab.updatedAt)}</td>
                        <td><div className="kitab-row-actions">{kitab.publicationStatus !== 'PUBLISHED' && kitab.publicationStatus !== 'ARCHIVED' && <button className="manage-files" type="button" onClick={() => apiRequest(`/kitabs/${kitab.id}`, { method: 'PATCH', body: { publicationStatus: 'PUBLISHED' } }).then(loadKitabs).catch((error) => setFeedback({ error: error.message, success: '' }))}>Publish</button>}{kitab.publicationStatus !== 'ARCHIVED' && <button className="danger" type="button" aria-label={`Archive ${kitab.title}`} onClick={() => archiveKitab(kitab)}><Icon name="trash" size={13} /></button>}</div></td>
                      </tr>
                    )
                  })}
                  {!kitabs.length && <tr><td colSpan="5">No kitabs found.</td></tr>}
                </tbody>
              </table>
            </div>
            <div className="announce-table-footer"><span>Showing {kitabs.length} kitabs</span></div>
          </section>
        </div>
      </section>
    </main>
  )
}

const eventTypes = [
  ['MUHADERA', 'Muhadera'],
  ['WELCOME', 'Welcome Program'],
  ['FAREWELL', 'Farewell / Graduation'],
  ['GENERAL', 'General Campus'],
]

function localDateInput() {
  const date = new Date()
  return `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}-${String(date.getDate()).padStart(2, '0')}`
}

function EventsManager({ onNavigate, onLogout, admin }) {
  const [eventTitle, setEventTitle] = useState('')
  const [eventType, setEventType] = useState('GENERAL')
  const [startDate, setStartDate] = useState(localDateInput)
  const [startTime, setStartTime] = useState('16:00')
  const [endTime, setEndTime] = useState('17:30')
  const [location, setLocation] = useState('')
  const [description, setDescription] = useState('')
  const [events, setEvents] = useState([])
  const [feedback, setFeedback] = useState({ error: '', success: '' })
  const [busy, setBusy] = useState(false)

  async function loadEvents() {
    const result = await apiRequest('/events/admin/all?page=1&limit=100')
    setEvents(result.data || [])
  }

  useEffect(() => {
    Promise.resolve().then(loadEvents).catch((error) => setFeedback({ error: error.message, success: '' }))
  }, [])

  async function saveEvent(publish) {
    if (!eventTitle.trim() || !description.trim() || !location.trim()) {
      setFeedback({ error: 'Title, description, and location are required.', success: '' })
      return
    }
    setBusy(true)
    setFeedback({ error: '', success: '' })
    try {
      const startsAt = new Date(`${startDate}T${startTime}`).toISOString()
      const endsAt = new Date(`${startDate}T${endTime}`).toISOString()
      const created = await apiRequest('/events', {
        method: 'POST',
        body: { title: eventTitle.trim(), description: description.trim(), location: location.trim(), category: eventType, startsAt, endsAt },
      })
      if (publish) await apiRequest(`/events/${created.data.id}/publish`, { method: 'POST' })
      setEventTitle('')
      setDescription('')
      setLocation('')
      await loadEvents()
      setFeedback({ error: '', success: publish ? 'Event published.' : 'Event saved as a draft.' })
    } catch (error) {
      setFeedback({ error: error.message, success: '' })
    } finally {
      setBusy(false)
    }
  }

  async function archiveEvent(event) {
    if (!window.confirm(`Archive “${event.title}”?`)) return
    try {
      await apiRequest(`/events/${event.id}`, { method: 'DELETE' })
      await loadEvents()
      setFeedback({ error: '', success: 'Event archived.' })
    } catch (error) {
      setFeedback({ error: error.message, success: '' })
    }
  }

  return (
    <main className="dashboard-shell">
      <Sidebar activePath="/events" onNavigate={onNavigate} onLogout={onLogout} />
      <section className="dashboard-content">
        <DashboardHeader section="Events Manager" admin={admin} />

        <div className="dashboard-main events-main">
          <div className="announce-heading">
            <div>
              <h1>Campus & Mesjid Events</h1>
              <p>Bring the community together. Plan and publish upcoming events.</p>
            </div>
            <button className="announce-create" type="button" onClick={() => window.scrollTo({ top: 0, behavior: 'smooth' })}>
              <Icon name="plus" size={15} /> Create New Event
            </button>
          </div>

          {feedback.error && <p className="api-feedback error" role="alert">{feedback.error}</p>}
          {feedback.success && <p className="api-feedback success" role="status">{feedback.success}</p>}
          <section className="announce-card event-form-card">
            <div className="event-grid event-grid-top">
              <label className="announce-field">
                <span>Event Title</span>
                <input value={eventTitle} onChange={(event) => setEventTitle(event.target.value)} />
              </label>
              <label className="announce-field">
                <span>Event Type</span>
                <select value={eventType} onChange={(event) => setEventType(event.target.value)}>
                  {eventTypes.map(([value, label]) => (
                    <option key={value} value={value}>{label}</option>
                  ))}
                </select>
                <small>Choose the event category.</small>
              </label>
            </div>

            <div className="event-grid event-grid-datetime">
              <label className="announce-field">
                <span>Start Date</span>
                <div className="input-with-icon">
                  <input type="date" value={startDate} onChange={(event) => setStartDate(event.target.value)} />
                  <Icon name="calendar" size={14} />
                </div>
              </label>
              <label className="announce-field">
                <span>Start Time</span>
                <div className="input-with-icon">
                  <input type="time" value={startTime} onChange={(event) => setStartTime(event.target.value)} />
                  <Icon name="clock" size={14} />
                </div>
              </label>
              <label className="announce-field">
                <span>End Time</span>
                <div className="input-with-icon">
                  <input type="time" value={endTime} onChange={(event) => setEndTime(event.target.value)} />
                  <Icon name="clock" size={14} />
                </div>
              </label>
              <label className="announce-field">
                <span>Location</span>
                <div className="input-with-icon">
                  <input value={location} onChange={(event) => setLocation(event.target.value)} />
                  <Icon name="pin" size={14} />
                </div>
              </label>
            </div>

            <div className="event-grid event-grid-top">
              <label className="announce-field">
                <span>Event Description</span>
                <input value={description} onChange={(event) => setDescription(event.target.value)} />
              </label>
            </div>

            <div className="announce-actions">
              <button className="announce-draft" type="button" disabled={busy} onClick={() => saveEvent(false)}>Save Draft</button>
              <button className="announce-publish" type="button" disabled={busy} onClick={() => saveEvent(true)}>{busy ? 'Saving…' : 'Publish Event'}</button>
              <span className="announce-note">Published events appear in the student campus calendar.</span>
            </div>
          </section>

          <section className="announce-list-card">
            <div className="announce-list-heading">
              <h2>Scheduled Events</h2>
              <span>{events.length} records</span>
            </div>
            <div className="table-wrap">
              <table>
                <thead>
                  <tr>
                    <th>Event Title</th>
                    <th>Type</th>
                    <th>Date &amp; Time</th>
                    <th>Location</th>
                    <th>Status</th>
                    <th>Actions</th>
                  </tr>
                </thead>
                <tbody>
                  {events.map((event) => (
                    <tr key={event.id}>
                      <td>{event.title}</td>
                      <td>{event.category}</td>
                      <td>{formatDateTime(event.startsAt)} – {formatDateTime(event.endsAt)}</td>
                      <td>{event.location}</td>
                      <td><span className={`status-pill ${event.publicationStatus.toLowerCase()}`}>{event.publicationStatus}</span></td>
                      <td>
                        <div className="event-row-actions">
                          {event.publicationStatus === 'DRAFT' && <button type="button" onClick={() => apiRequest(`/events/${event.id}/publish`, { method: 'POST' }).then(loadEvents).catch((error) => setFeedback({ error: error.message, success: '' }))}>Publish</button>}
                          {event.publicationStatus !== 'ARCHIVED' && <button type="button" className="danger" aria-label={`Archive ${event.title}`} onClick={() => archiveEvent(event)}><Icon name="circleX" size={13} /></button>}
                        </div>
                      </td>
                    </tr>
                  ))}
                  {!events.length && <tr><td colSpan="6">No events found.</td></tr>}
                </tbody>
              </table>
            </div>
            <div className="announce-table-footer">
              <span>Showing {events.length} events · Times shown in your browser’s local timezone</span>
              <div>
                <button type="button" aria-label="Previous page">‹</button>
                <strong>1</strong>
                <button type="button" aria-label="Next page">›</button>
              </div>
            </div>
          </section>
        </div>
      </section>
    </main>
  )
}

function ProfileSecurity({ onNavigate, onLogout, admin }) {
  const initials = (admin?.name || 'Admin')
    .split(' ')
    .map((part) => part[0])
    .join('')
    .slice(0, 2)
    .toUpperCase()

  return (
    <main className="dashboard-shell">
      <Sidebar activePath="/profile" onNavigate={onNavigate} onLogout={onLogout} />
      <section className="dashboard-content">
        <DashboardHeader section="Profile & Security" admin={admin} />

        <div className="dashboard-main profile-main">
          <div className="announce-heading">
            <div>
              <h1>Administrator Account</h1>
              <p>Account details returned by the authentication API.</p>
            </div>
          </div>

          <div className="profile-grid">
            <section className="profile-card">
              <h2>Profile Details</h2>
              <p className="profile-card-subtitle">Your authenticated administrator identity.</p>

              <div className="profile-identity">
                <div className="profile-avatar-large">{initials}</div>
              </div>

              <label className="announce-field">
                <span>Full Name</span>
                <input readOnly value={admin?.name || ''} />
              </label>

              <label className="announce-field">
                <span>Email Address</span>
                <input type="email" readOnly value={admin?.email || ''} />
              </label>

              <label className="announce-field">
                <span>Role</span>
                <div className="input-with-icon">
                  <input readOnly value={admin?.role || 'ADMIN'} />
                  <Icon name="lock" size={14} />
                </div>
              </label>
              <p className="field-note">Profile editing and password changes are not currently exposed by the API.</p>
            </section>
          </div>

          <section className="profile-save-card">
            <div>
              <strong>Account status</strong>
              <p>Authenticated session is active.</p>
            </div>
          </section>

          <div className="profile-status-row">
            <span className="status-pill">Account active</span>
            <span>Administrator ID: {admin?.id || '—'}</span>
            <span>{admin?.email}</span>
          </div>
        </div>
      </section>
    </main>
  )
}

function App() {
  const [path, setPath] = useState(() => {
    const storedPath = window.location.pathname
    const hasToken = Boolean(localStorage.getItem('adminAccessToken'))
    if (storedPath === '/' || (storedPath === '/login' && hasToken)) return hasToken ? '/dashboard' : '/login'
    if (!hasToken) return '/login'
    return storedPath
  })
  const [admin, setAdmin] = useState(() => {
    try {
      return JSON.parse(localStorage.getItem('adminUser') || 'null')
    } catch {
      return null
    }
  })
  const [authError, setAuthError] = useState('')
  const [authLoading, setAuthLoading] = useState(false)

  function navigate(nextPath) {
    const safePath = nextPath !== '/login' && !localStorage.getItem('adminAccessToken')
      ? '/login'
      : nextPath
    window.history.pushState({}, '', safePath)
    setPath(safePath)
  }

  function logout() {
    localStorage.removeItem('adminAccessToken')
    localStorage.removeItem('adminUser')
    setAdmin(null)
    navigate('/login')
  }

  async function login(credentials) {
    setAuthLoading(true)
    setAuthError('')
    try {
      const result = await apiRequest('/admin/auth/login', {
        auth: false,
        method: 'POST',
        body: credentials,
      })
      localStorage.setItem('adminAccessToken', result.data.accessToken)
      localStorage.setItem('adminUser', JSON.stringify(result.data.admin))
      setAdmin(result.data.admin)
      navigate('/dashboard')
    } catch (error) {
      setAuthError(error.message)
    } finally {
      setAuthLoading(false)
    }
  }

  useEffect(() => {
    function handlePopState() {
      const requestedPath = window.location.pathname
      const safePath = requestedPath !== '/login' && !localStorage.getItem('adminAccessToken')
        ? '/login'
        : requestedPath
      if (safePath !== requestedPath) window.history.replaceState({}, '', safePath)
      setPath(safePath)
    }

    function handleSessionExpired() {
      localStorage.removeItem('adminAccessToken')
      localStorage.removeItem('adminUser')
      setAdmin(null)
      window.history.pushState({}, '', '/login')
      setPath('/login')
      setAuthError('Your session expired. Please sign in again.')
    }

    window.addEventListener('popstate', handlePopState)
    window.addEventListener('admin-session-expired', handleSessionExpired)
    return () => {
      window.removeEventListener('popstate', handlePopState)
      window.removeEventListener('admin-session-expired', handleSessionExpired)
    }
  }, [])

  if (path === '/dashboard') {
    return <Dashboard onNavigate={navigate} onLogout={logout} admin={admin} />
  }

  if (path === '/announcements') {
    return <AnnounceManager onNavigate={navigate} onLogout={logout} admin={admin} />
  }

  if (path === '/kitabs') {
    return <KitabsMedia onNavigate={navigate} onLogout={logout} admin={admin} />
  }

  if (path === '/events') {
    return <EventsManager onNavigate={navigate} onLogout={logout} admin={admin} />
  }

  if (path === '/profile') {
    return <ProfileSecurity onNavigate={navigate} onLogout={logout} admin={admin} />
  }

  return (
    <main className="page-shell">
      <section className="auth-stage">
        <div className="stage-panel">
          <AuthCard error={authError} loading={authLoading} onLogin={login} />
        </div>
      </section>
    </main>
  )
}

export default App
