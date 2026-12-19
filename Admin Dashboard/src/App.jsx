import { useEffect, useState } from 'react'
import { apiRequest, clearAdminSession, getAdminSession, saveAdminSession } from './api.js'
import './App.css'
import './Dashboard.css'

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

function PasswordField({ id, label, placeholder, compact, name = id }) {
  const [visible, setVisible] = useState(false)

  return (
    <label className="field password-field" htmlFor={id}>
      <span className="field-label">{label}</span>
      <div className="input-wrap">
        <input
          id={id}
          name={name}
          type={visible ? 'text' : 'password'}
          placeholder={placeholder}
          className={compact ? 'compact-input' : ''}
          required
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

function AuthCard({ mode, invitationToken, onLogin, onRegister, onAcceptInvitation, onNavigate }) {
  const isRegister = mode === 'register'
  const isInvite = isRegister && Boolean(invitationToken)
  const [error, setError] = useState('')
  const [notice, setNotice] = useState('')
  const [submitting, setSubmitting] = useState(false)

  async function submit(event) {
    event.preventDefault()
    const formElement = event.currentTarget
    const form = new FormData(formElement)
    setError('')
    setNotice('')
    setSubmitting(true)

    try {
      if (!isRegister) {
        await onLogin({ email: form.get('email'), password: form.get('password') })
      } else if (isInvite) {
        if (form.get('password') !== form.get('confirmPassword')) {
          throw new Error('Password and confirmation do not match.')
        }
        await onAcceptInvitation({
          token: invitationToken,
          name: form.get('fullName'),
          password: form.get('password'),
        })
      } else {
        await onRegister({
          name: form.get('fullName'),
          email: form.get('email'),
          reason: form.get('reason'),
        })
        setNotice('Access request submitted. A system owner will review it and send you an invitation.')
        formElement.reset()
      }
    } catch (submitError) {
      setError(submitError.message)
    } finally {
      setSubmitting(false)
    }
  }

  const heading = isInvite
    ? 'Create Admin Account'
    : isRegister
      ? 'Request Admin Access'
      : 'Admin Portal Sign In'
  const subtitle = isInvite
    ? 'Choose a password to activate your administrator profile.'
    : isRegister
      ? 'Submit your details for review. Approved requests receive an invitation link.'
      : 'Enter your admin email and credentials to manage campus portals.'

  return (
    <div className="card-shell">
      <main className="auth-card">
        <BrandMark />
        <h1>{heading}</h1>
        <p className="subtitle">{subtitle}</p>

        <form onSubmit={submit}>
          {isRegister && (
            <label className="field" htmlFor="full-name">
              <span className="field-label">Full Name</span>
              <input id="full-name" name="fullName" type="text" placeholder="Enter your name" required />
            </label>
          )}

          {!isInvite && (
            <label className="field" htmlFor="email">
              <span className="field-label">{isRegister ? 'Admin Email' : 'Email address'}</span>
              <input
                id="email"
                name="email"
                type="email"
                placeholder="admin@medersa.edu"
                autoComplete="email"
                required
              />
            </label>
          )}

          {isInvite && (
            <>
              <PasswordField id="create-password" name="password" label="Create Password" placeholder="8+ characters" compact />
              <p className="password-tip">Use at least 8 characters, including a number.</p>
              <PasswordField id="confirm-password" name="confirmPassword" label="Confirm Password" placeholder="••••••••••" compact />
            </>
          )}

          {isRegister && !isInvite && (
            <label className="field" htmlFor="reason">
              <span className="field-label">Reason for Access</span>
              <textarea
                id="reason"
                name="reason"
                rows="3"
                placeholder="Tell the system owner why you need administrator access"
              />
            </label>
          )}

          {!isRegister && (
            <>
              <PasswordField id="password" name="password" label="Password" placeholder="••••••••" />
              <p className="field-note">For password recovery, contact the system owner.</p>
            </>
          )}

          {error && <p className="form-error" role="alert">{error}</p>}
          {notice && <p className="form-notice" role="status">{notice}</p>}
          <button className="primary-button" type="submit" disabled={submitting}>
            {submitting
              ? 'Submitting…'
              : isInvite
                ? 'Complete Registration'
                : isRegister
                  ? 'Submit Access Request'
                  : 'Sign in to Dashboard'}
          </button>
        </form>

        {isRegister ? (
          <p className="account-link">
            Already have an account? <button type="button" onClick={() => onNavigate('/login')}>Sign In</button>
          </p>
        ) : (
          <p className="account-link">
            Need admin access? <button type="button" onClick={() => onNavigate('/register')}>Request an account</button>
          </p>
        )}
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

function useAdminSearch() {
  const [query, setQuery] = useState('')

  useEffect(() => {
    function handleSearch(event) {
      setQuery(event.detail)
    }

    window.addEventListener('medaris-admin-search', handleSearch)
    return () => window.removeEventListener('medaris-admin-search', handleSearch)
  }, [])

  return query.trim().toLowerCase()
}

function Sidebar({ activePath, onNavigate }) {
  const items = [
    ['grid', 'Overview Dashboard', '/dashboard'],
    ['megaphone', 'Announce Manager', '/announcements'],
    ['book', 'Kitabs & Media', '/kitabs'],
    ['calendar', 'Events Manager', '/events'],
    ['shield', 'Profile & Security', '/profile'],
    ['lock', 'Access Requests', '/access-requests'],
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
        <p>Contact the system owner for administrator support.</p>
      </div>

      <button className="logout-button" type="button" onClick={() => onNavigate('/login')}>
        <Icon name="logout" size={16} />
        <span>Log Out</span>
      </button>

      <div className="sidebar-footer">Campus Medresa &nbsp;/&nbsp; Admin v1.0</div>
    </aside>
  )
}

function DashboardHeader({ section, onNavigate, searchable = true }) {
  const admin = getAdminSession()?.admin
  const [query, setQuery] = useState('')

  function updateSearch(value) {
    setQuery(value)
    window.dispatchEvent(new CustomEvent('medaris-admin-search', { detail: value }))
  }

  return (
    <header className="dashboard-header">
      <div className="breadcrumb">Home <span>/</span> {section}</div>
      <div className="header-actions">
        {searchable && <label className="search-box">
          <Icon name="search" size={15} />
          <input value={query} onChange={(event) => updateSearch(event.target.value)} placeholder="Search content" aria-label="Search content" />
        </label>}
        <button className="profile-button" type="button" onClick={() => onNavigate('/profile')}>
          <span className="profile-avatar">{admin?.name?.slice(0, 2).toUpperCase() || 'AD'}</span>
          <span>{admin?.name || 'Administrator'}</span>
          <span className="profile-caret">⌄</span>
        </button>
      </div>
    </header>
  )
}

function Dashboard({ onNavigate }) {
  const search = useAdminSearch()
  const [summary, setSummary] = useState(null)
  const [loadError, setLoadError] = useState('')

  useEffect(() => {
    let active = true
    Promise.all([
      apiRequest('/api/admin/announcements?limit=100'),
      apiRequest('/api/admin/kitabs/admin/all?limit=100'),
      apiRequest('/api/admin/events/admin/all?limit=100'),
    ])
      .then(([announcements, kitabs, events]) => {
        if (active) setSummary({ announcements: announcements.data, kitabs: kitabs.data, events: events.data })
      })
      .catch((error) => {
        if (active) setLoadError(error.message)
      })

    return () => { active = false }
  }, [])

  const announcements = summary?.announcements || []
  const kitabs = summary?.kitabs || []
  const events = summary?.events || []
  const admin = getAdminSession()?.admin
  const stats = [
    ['clock', 'Total Active Kitabs', summary ? String(kitabs.filter((item) => item.publicationStatus === 'PUBLISHED').length) : '…', 'Published kitabs', 'Live API data'],
    ['megaphone', 'Published Announcements', summary ? String(announcements.filter((item) => item.publicationStatus === 'PUBLISHED').length) : '…', 'Published announcements', 'Live API data'],
    ['calendar', 'Upcoming Events', summary ? String(events.filter((item) => item.publicationStatus === 'PUBLISHED' && new Date(item.startsAt) >= new Date()).length) : '…', 'Published events', 'Live API data'],
  ]

  const activities = [
    ...announcements.map((item) => [item.title, admin?.name || 'Administrator', 'Announcements', item.updatedAt]),
    ...kitabs.map((item) => [item.title, admin?.name || 'Administrator', 'Kitabs & Media', item.updatedAt]),
    ...events.map((item) => [item.title, admin?.name || 'Administrator', 'Events Manager', item.updatedAt]),
  ].sort((first, second) => new Date(second[3]) - new Date(first[3])).slice(0, 5)
  const visibleActivities = activities.filter((item) => item.slice(0, 3).join(' ').toLowerCase().includes(search))

  return (
    <main className="dashboard-shell">
      <Sidebar activePath="/dashboard" onNavigate={onNavigate} />
      <section className="dashboard-content">
        <DashboardHeader section="Dashboard Overview" onNavigate={onNavigate} />

        <div className="dashboard-main">
          <div className="welcome-row">
            <div>
              <h1>Assalamu alaikum, {admin?.name || 'Admin'}</h1>
              <p>Manage announcements, digital kitabs, audio tracks, and campus events.</p>
            </div>
            <div className="date-chip"><Icon name="calendar" size={15} /> {new Date().toLocaleDateString()}</div>
          </div>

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
              <h2>Recent Content Updates</h2>
              <span>Latest changes across your portal</span>
            </div>
            {loadError && <p className="form-error" role="alert">{loadError}</p>}
            <div className="table-wrap">
              <table>
                <thead><tr><th>Action Type</th><th>Admin User</th><th>Target Module</th><th>Timestamp</th><th>Status</th></tr></thead>
                <tbody>
                  {visibleActivities.map(([action, user, module, time]) => (
                    <tr key={`${module}-${action}`}><td>{action}</td><td>{user}</td><td>{module}</td><td>{time ? new Date(time).toLocaleString() : '—'}</td><td><span className="status-pill">Current</span></td></tr>
                  ))}
                  {summary && visibleActivities.length === 0 && <tr><td colSpan="5">No matching content updates.</td></tr>}
                </tbody>
              </table>
            </div>
            <div className="table-footer"><span>Showing {visibleActivities.length} of {activities.length} recent updates</span></div>
          </section>
        </div>

        <footer className="dashboard-footer">
          <span><i><Icon name="circleCheck" size={12} /></i> {loadError ? 'API connection unavailable.' : summary ? 'Connected to the API.' : 'Loading dashboard data…'}</span>
          <span>Last synced {summary ? new Date().toLocaleTimeString() : '—'}</span>
        </footer>
      </section>
    </main>
  )
}

const audienceOptions = ['General', 'Qirat', 'Qirat Program Only']

function AnnounceManager({ onNavigate }) {
  const search = useAdminSearch()
  const [title, setTitle] = useState('')
  const [audience, setAudience] = useState(audienceOptions[0])
  const [body, setBody] = useState('')
  const [announcements, setAnnouncements] = useState([])
  const [editingId, setEditingId] = useState(null)
  const [error, setError] = useState('')
  const [notice, setNotice] = useState('')
  const [loading, setLoading] = useState(true)
  const [saving, setSaving] = useState(false)

  async function loadAnnouncements() {
    const response = await apiRequest('/api/admin/announcements?limit=100')
    setAnnouncements(response.data)
  }

  useEffect(() => {
    let active = true
    apiRequest('/api/admin/announcements?limit=100')
      .then((response) => { if (active) setAnnouncements(response.data) })
      .catch((loadError) => { if (active) setError(loadError.message) })
      .finally(() => { if (active) setLoading(false) })
    return () => { active = false }
  }, [])

  function resetForm() {
    setTitle('')
    setAudience(audienceOptions[0])
    setBody('')
    setEditingId(null)
  }

  function editAnnouncement(item) {
    setEditingId(item.id)
    setTitle(item.title)
    setAudience(item.category)
    setBody(item.body)
    setError('')
    setNotice('')
  }

  async function saveAnnouncement(publish) {
    setSaving(true)
    setError('')
    setNotice('')
    try {
      const payload = { title: title.trim(), body: body.trim(), category: audience }
      const response = editingId
        ? await apiRequest(`/api/admin/announcements/${editingId}`, { method: 'PATCH', body: payload })
        : await apiRequest('/api/admin/announcements', { method: 'POST', body: payload })
      const id = response.data.id
      if (publish && response.data.publicationStatus !== 'PUBLISHED') {
        await apiRequest(`/api/admin/announcements/${id}/publish`, { method: 'POST', body: {} })
      }
      await loadAnnouncements()
      resetForm()
      setNotice(publish ? 'Announcement published.' : 'Draft saved.')
    } catch (saveError) {
      setError(saveError.message)
    } finally {
      setSaving(false)
    }
  }

  async function archiveAnnouncement(id) {
    if (!window.confirm('Archive this announcement?')) return
    setError('')
    try {
      await apiRequest(`/api/admin/announcements/${id}`, { method: 'DELETE' })
      await loadAnnouncements()
      setNotice('Announcement archived.')
    } catch (archiveError) {
      setError(archiveError.message)
    }
  }

  return (
    <main className="dashboard-shell">
      <Sidebar activePath="/announcements" onNavigate={onNavigate} />
      <section className="dashboard-content">
        <DashboardHeader section="Announce Manager" onNavigate={onNavigate} />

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
                <span>Category</span>
                <select value={audience} onChange={(event) => setAudience(event.target.value)}>
                  {!audienceOptions.includes(audience) && <option>{audience}</option>}
                  {audienceOptions.map((option) => (
                    <option key={option}>{option}</option>
                  ))}
                </select>
                <small>Category is stored with the announcement and used by the API.</small>
              </label>
            </div>

            <label className="announce-field announce-body-field">
              <span>Announcement Body</span>
              <div className="editor">
                <textarea
                  value={body}
                  onChange={(event) => setBody(event.target.value)}
                  placeholder="Tuesday class moved to Room B-204. Lesson 03 PDF and audio are now available in Kitabs & Media. Please review the material before our next session."
                />
              </div>
            </label>

            <div className="announce-actions">
              <button className="announce-publish" type="button" disabled={saving} onClick={() => saveAnnouncement(true)}>
                {saving ? 'Saving…' : editingId ? 'Save and Publish' : 'Publish Announcement'}
              </button>
              <button className="announce-draft" type="button" disabled={saving} onClick={() => saveAnnouncement(false)}>
                Save as Draft
              </button>
              {editingId && <button className="announce-draft" type="button" onClick={resetForm}>Cancel edit</button>}
              <span className="announce-note">Visible to your selected audience after publishing</span>
            </div>
            {error && <p className="form-error" role="alert">{error}</p>}
            {notice && <p className="form-notice" role="status">{notice}</p>}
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
                    <th>Category</th>
                    <th>Date Posted</th>
                    <th>Status</th>
                    <th>Actions</th>
                  </tr>
                </thead>
                <tbody>
                  {announcements.filter((item) => `${item.title} ${item.body} ${item.category} ${item.publicationStatus}`.toLowerCase().includes(search)).map((item) => (
                    <tr key={item.id}>
                      <td>{item.title}</td>
                      <td>{item.category}</td>
                      <td>{new Date(item.publishedAt || item.updatedAt).toLocaleDateString()}</td>
                      <td>
                        <span className={`status-pill ${item.publicationStatus.toLowerCase()}`}>{item.publicationStatus}</span>
                      </td>
                      <td>
                        <div className="row-actions">
                          <button type="button" aria-label={`Edit ${item.title}`} onClick={() => editAnnouncement(item)}><Icon name="edit" size={13} /></button>
                          {item.publicationStatus !== 'ARCHIVED' && <button type="button" className="danger" aria-label={`Archive ${item.title}`} onClick={() => archiveAnnouncement(item.id)}><Icon name="trash" size={13} /></button>}
                        </div>
                      </td>
                    </tr>
                  ))}
                  {!loading && announcements.filter((item) => `${item.title} ${item.body} ${item.category} ${item.publicationStatus}`.toLowerCase().includes(search)).length === 0 && <tr><td colSpan="5">No matching announcements.</td></tr>}
                </tbody>
              </table>
            </div>
            <div className="announce-table-footer">
              <span>{loading ? 'Loading announcements…' : `Showing ${announcements.length} announcements`}</span>
            </div>
          </section>
        </div>
      </section>
    </main>
  )
}

function KitabsMedia({ onNavigate }) {
  const search = useAdminSearch()
  const [kitabName, setKitabName] = useState('')
  const [description, setDescription] = useState('')
  const [pdfFile, setPdfFile] = useState(null)
  const [lessons, setLessons] = useState([])
  const [kitabs, setKitabs] = useState([])
  const [selectedKitab, setSelectedKitab] = useState(null)
  const [error, setError] = useState('')
  const [notice, setNotice] = useState('')
  const [loading, setLoading] = useState(true)
  const [saving, setSaving] = useState(false)

  async function loadKitabs() {
    const response = await apiRequest('/api/admin/kitabs/admin/all?limit=100')
    setKitabs(response.data)
  }

  useEffect(() => {
    let active = true
    apiRequest('/api/admin/kitabs/admin/all?limit=100')
      .then((response) => { if (active) setKitabs(response.data) })
      .catch((loadError) => { if (active) setError(loadError.message) })
      .finally(() => { if (active) setLoading(false) })
    return () => { active = false }
  }, [])

  function addLesson() {
    const number = String(lessons.length + 1).padStart(2, '0')
    setLessons((list) => [...list, { title: `Lesson ${number}`, file: null }])
  }

  function removeLesson(index) {
    setLessons((list) => list.filter((_, position) => position !== index))
  }

  function chooseLessonFile(index, file) {
    if (!file) return
    setLessons((list) => list.map((lesson, position) => (
      position === index
          ? { ...lesson, file }
        : lesson
    )))
  }

  async function saveKitab() {
    setSaving(true)
    setError('')
    setNotice('')
    try {
      const created = await apiRequest('/api/admin/kitabs', {
        method: 'POST',
        body: { title: kitabName.trim(), description: description.trim(), category: 'Qirat' },
      })
      const kitabId = created.data.id

      if (pdfFile) {
        const formData = new FormData()
        formData.append('file', pdfFile)
        formData.append('publicationStatus', 'PUBLISHED')
        await apiRequest(`/api/admin/material-files/${kitabId}/PDF`, { method: 'POST', body: formData, formData: true })
      }

      for (const [index, lesson] of lessons.entries()) {
        if (!lesson.file) continue
        const formData = new FormData()
        formData.append('file', lesson.file)
        formData.append('trackNumber', String(index + 1))
        formData.append('publicationStatus', 'PUBLISHED')
        await apiRequest(`/api/admin/material-files/${kitabId}/AUDIO`, { method: 'POST', body: formData, formData: true })
      }

      await apiRequest(`/api/admin/kitabs/${kitabId}`, {
        method: 'PATCH',
        body: { publicationStatus: 'PUBLISHED' },
      })
      setKitabName('')
      setDescription('')
      setPdfFile(null)
      setLessons([])
      await loadKitabs()
      setNotice('Kitab published.')
    } catch (saveError) {
      setError(saveError.message)
    } finally {
      setSaving(false)
    }
  }

  async function deleteKitab(kitab) {
    if (!window.confirm(`Archive “${kitab.title}”?`)) return
    setError('')
    try {
      await apiRequest(`/api/admin/kitabs/${kitab.id}`, { method: 'DELETE' })
      await loadKitabs()
      setNotice('Kitab archived.')
    } catch (deleteError) {
      setError(deleteError.message)
    }
  }

  async function deleteMaterialFile(file) {
    if (!window.confirm(`Delete “${file.fileName}”?`)) return
    setError('')
    try {
      await apiRequest(`/api/admin/material-files/${file.id}`, { method: 'DELETE' })
      await loadKitabs()
      const refreshed = await apiRequest('/api/admin/kitabs/admin/all?limit=100')
      setSelectedKitab(refreshed.data.find((item) => item.id === selectedKitab?.id) || null)
    } catch (deleteError) {
      setError(deleteError.message)
    }
  }

  return (
    <main className="dashboard-shell">
      <Sidebar activePath="/kitabs" onNavigate={onNavigate} />
      <section className="dashboard-content">
        <DashboardHeader section="Kitabs & Media" onNavigate={onNavigate} />

        <div className="dashboard-main kitabs-main">
          <div className="announce-heading">
            <div>
              <h1>Kitab Repository & Media Management</h1>
              <p>Organize digital texts and their companion lesson recordings.</p>
            </div>
            <button className="announce-create" type="button" onClick={() => document.getElementById('kitab-title')?.focus()}>
              <Icon name="plus" size={15} /> Upload New Kitab
            </button>
          </div>

          <section className="announce-card kitab-form-card">
            <div className="kitab-form-grid">
              <div className="kitab-form-left">
                <label className="announce-field">
                  <span>Kitab Name</span>
                  <input id="kitab-title" value={kitabName} onChange={(event) => setKitabName(event.target.value)} />
                </label>
                <label className="announce-field">
                  <span>Kitab Description</span>
                  <input value={description} onChange={(event) => setDescription(event.target.value)} />
                </label>

                <div className="pdf-dropzone">
                  <span className="pdf-icon"><Icon name="file" size={18} /></span>
                  <div className="pdf-info">
                    <strong>Upload Kitab PDF (Max 25MB)</strong>
                    <p>Drag and drop a PDF, or choose a file</p>
                    {pdfFile && (
                      <small><Icon name="check" size={11} /> {pdfFile.name} · {(pdfFile.size / (1024 * 1024)).toFixed(1)} MB · selected</small>
                    )}
                  </div>
                  <label className="choose-button">
                    Choose PDF
                    <input
                      type="file"
                      accept="application/pdf"
                      onChange={(event) => setPdfFile(event.target.files[0] || null)}
                    />
                  </label>
                </div>

                <button className="announce-publish kitab-save" type="button" disabled={saving} onClick={saveKitab}>
                  {saving ? 'Uploading…' : 'Save and Publish Kitab'}
                </button>
              </div>

              <div className="kitab-form-right">
                <div className="tracks-heading">
                  <strong>Lesson audio tracks</strong>
                  <span>{lessons.filter((lesson) => lesson.file).length} files selected</span>
                </div>
                <p className="tracks-note">Attach an MP3 to each lesson. Files are played in lesson order.</p>

                <div className="lesson-list">
                  {lessons.map((lesson, index) => (
                    <div className="lesson-row" key={`${lesson.title}-${index}`}>
                      <span className="lesson-icon"><Icon name="music" size={14} /></span>
                      <div className="lesson-info">
                        <strong>{lesson.title}</strong>
                        <span>{lesson.file?.name || 'No file selected'}</span>
                      </div>
                      <div className="lesson-meta">
                        <span>{lesson.duration}</span>
                        <span>{lesson.file ? `${(lesson.file.size / (1024 * 1024)).toFixed(1)} MB` : 'No file'}</span>
                      </div>
                      <label className="lesson-choose">
                        Choose MP3
                        <input
                          type="file"
                          accept="audio/*"
                          onChange={(event) => chooseLessonFile(index, event.target.files[0])}
                        />
                      </label>
                      <button
                        className="lesson-remove"
                        type="button"
                        aria-label={`Remove ${lesson.title}`}
                        onClick={() => removeLesson(index)}
                      >
                        <Icon name="x" size={12} />
                      </button>
                    </div>
                  ))}
                </div>

                <button className="add-lesson" type="button" onClick={addLesson}>
                  <Icon name="plus" size={12} /> Add another lesson
                </button>

                <p className="tracks-footer">Uploads require Cloudflare R2 storage configured on the API.</p>
              </div>
            </div>
          </section>

          {error && <p className="form-error" role="alert">{error}</p>}
          {notice && <p className="form-notice" role="status">{notice}</p>}

          <section className="announce-list-card">
            <div className="announce-list-heading">
              <h2>Kitabs</h2>
              <span>{kitabs.filter((item) => item.publicationStatus === 'PUBLISHED').length} published</span>
            </div>
            <div className="table-wrap">
              <table>
                <thead>
                  <tr>
                    <th>Kitab Title</th>
                    <th>Category</th>
                    <th>Attached Files</th>
                    <th>Status</th>
                    <th>Actions</th>
                  </tr>
                </thead>
                <tbody>
                  {kitabs.filter((kitab) => `${kitab.title} ${kitab.description || ''} ${kitab.category} ${kitab.publicationStatus}`.toLowerCase().includes(search)).map((kitab) => (
                    <tr key={kitab.id}>
                      <td>{kitab.title}</td>
                      <td>{kitab.category}</td>
                      <td>{kitab.files?.length || 0}</td>
                      <td><span className={`status-pill ${kitab.publicationStatus.toLowerCase()}`}>{kitab.publicationStatus}</span></td>
                      <td>
                        <div className="kitab-row-actions">
                          <button className="manage-files" type="button" onClick={() => setSelectedKitab(kitab)}>Manage Files</button>
                          {kitab.publicationStatus !== 'ARCHIVED' && <button className="danger" type="button" aria-label={`Archive ${kitab.title}`} onClick={() => deleteKitab(kitab)}><Icon name="trash" size={13} /></button>}
                        </div>
                      </td>
                    </tr>
                  ))}
                  {!loading && kitabs.filter((kitab) => `${kitab.title} ${kitab.description || ''} ${kitab.category} ${kitab.publicationStatus}`.toLowerCase().includes(search)).length === 0 && <tr><td colSpan="5">No matching kitabs.</td></tr>}
                </tbody>
              </table>
            </div>
            <div className="announce-table-footer">
              <span>{loading ? 'Loading kitabs…' : `Showing ${kitabs.length} kitabs`}</span>
            </div>
          </section>
          {selectedKitab && <section className="announce-list-card">
            <div className="announce-list-heading"><h2>{selectedKitab.title} files</h2><button type="button" onClick={() => setSelectedKitab(null)}>Close</button></div>
            {selectedKitab.files?.length
              ? selectedKitab.files.map((file) => <div className="lesson-row" key={file.id}><span>{file.fileRole}: {file.fileName}</span><button className="danger" type="button" onClick={() => deleteMaterialFile(file)}>Delete file</button></div>)
              : <p className="tracks-note">No files are attached.</p>}
          </section>}
        </div>
      </section>
    </main>
  )
}

const eventTypes = [
  { value: 'MUHADERA', label: 'Muhadera' },
  { value: 'WELCOME', label: 'Welcome Program' },
  { value: 'FAREWELL', label: 'Farewell / Graduation' },
  { value: 'GENERAL', label: 'General Campus' },
]

function EventsManager({ onNavigate }) {
  const search = useAdminSearch()
  const today = new Date().toISOString().slice(0, 10)
  const [eventTitle, setEventTitle] = useState('')
  const [eventType, setEventType] = useState(eventTypes[0].value)
  const [startDate, setStartDate] = useState(today)
  const [endDate, setEndDate] = useState(today)
  const [startTime, setStartTime] = useState('09:00')
  const [endTime, setEndTime] = useState('10:00')
  const [location, setLocation] = useState('')
  const [description, setDescription] = useState('')
  const [events, setEvents] = useState([])
  const [editingId, setEditingId] = useState(null)
  const [error, setError] = useState('')
  const [notice, setNotice] = useState('')
  const [loading, setLoading] = useState(true)
  const [saving, setSaving] = useState(false)

  async function loadEvents() {
    const response = await apiRequest('/api/admin/events/admin/all?limit=100')
    setEvents(response.data)
  }

  useEffect(() => {
    let active = true
    apiRequest('/api/admin/events/admin/all?limit=100')
      .then((response) => { if (active) setEvents(response.data) })
      .catch((loadError) => { if (active) setError(loadError.message) })
      .finally(() => { if (active) setLoading(false) })
    return () => { active = false }
  }, [])

  function resetForm() {
    setEventTitle('')
    setEventType(eventTypes[0].value)
    setStartDate(today)
    setEndDate(today)
    setStartTime('09:00')
    setEndTime('10:00')
    setLocation('')
    setDescription('')
    setEditingId(null)
  }

  function editEvent(item) {
    const starts = new Date(item.startsAt)
    const ends = new Date(item.endsAt)
    const datePart = (date) => `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}-${String(date.getDate()).padStart(2, '0')}`
    const timePart = (date) => `${String(date.getHours()).padStart(2, '0')}:${String(date.getMinutes()).padStart(2, '0')}`
    setEditingId(item.id)
    setEventTitle(item.title)
    setEventType(item.eventType)
    setStartDate(datePart(starts))
    setEndDate(datePart(ends))
    setStartTime(timePart(starts))
    setEndTime(timePart(ends))
    setLocation(item.location)
    setDescription(item.description)
    setError('')
    setNotice('')
  }

  async function saveEvent(publish) {
    setSaving(true)
    setError('')
    setNotice('')
    try {
      const payload = {
        title: eventTitle.trim(),
        description: description.trim(),
        location: location.trim(),
        category: eventType,
        startsAt: new Date(`${startDate}T${startTime}`).toISOString(),
        endsAt: new Date(`${endDate}T${endTime}`).toISOString(),
      }
      const response = editingId
        ? await apiRequest(`/api/admin/events/${editingId}`, { method: 'PATCH', body: payload })
        : await apiRequest('/api/admin/events', { method: 'POST', body: payload })
      if (publish && response.data.publicationStatus !== 'PUBLISHED') {
        await apiRequest(`/api/admin/events/${response.data.id}/publish`, { method: 'POST', body: {} })
      }
      await loadEvents()
      resetForm()
      setNotice(publish ? 'Event published.' : 'Event draft saved.')
    } catch (saveError) {
      setError(saveError.message)
    } finally {
      setSaving(false)
    }
  }

  async function archiveEvent(item) {
    if (!window.confirm(`Archive “${item.title}”?`)) return
    setError('')
    try {
      await apiRequest(`/api/admin/events/${item.id}`, { method: 'DELETE' })
      await loadEvents()
      setNotice('Event archived.')
    } catch (archiveError) {
      setError(archiveError.message)
    }
  }

  return (
    <main className="dashboard-shell">
      <Sidebar activePath="/events" onNavigate={onNavigate} />
      <section className="dashboard-content">
        <DashboardHeader section="Events Manager" onNavigate={onNavigate} />

        <div className="dashboard-main events-main">
          <div className="announce-heading">
            <div>
              <h1>Campus & Mesjid Events</h1>
              <p>Bring the community together. Plan and publish upcoming events.</p>
            </div>
            <button className="announce-create" type="button" onClick={resetForm}>
              <Icon name="plus" size={15} /> Create New Event
            </button>
          </div>

          <section className="announce-card event-form-card">
            <div className="event-grid event-grid-top">
              <label className="announce-field">
                <span>Event Title</span>
                <input value={eventTitle} onChange={(event) => setEventTitle(event.target.value)} />
              </label>
              <label className="announce-field">
                <span>Event Type</span>
                <select value={eventType} onChange={(event) => setEventType(event.target.value)}>
                  {eventTypes.map((type) => (
                    <option key={type.value} value={type.value}>{type.label}</option>
                  ))}
                </select>
                <small>Muhadera · Welcome Program · Farewell / Graduation · General Campus</small>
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
                <span>End Date</span>
                <div className="input-with-icon">
                  <input type="date" value={endDate} onChange={(event) => setEndDate(event.target.value)} />
                  <Icon name="calendar" size={14} />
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
              <button className="announce-publish" type="button" disabled={saving} onClick={() => saveEvent(true)}>
                {saving ? 'Saving…' : editingId ? 'Save and Publish' : 'Publish Event'}
              </button>
              <button className="announce-draft" type="button" disabled={saving} onClick={() => saveEvent(false)}>Save Draft</button>
              {editingId && <button className="announce-draft" type="button" onClick={resetForm}>Cancel edit</button>}
              <span className="announce-note">Published events appear in the student campus calendar.</span>
            </div>
          </section>
          {error && <p className="form-error" role="alert">{error}</p>}
          {notice && <p className="form-notice" role="status">{notice}</p>}

          <section className="announce-list-card">
            <div className="announce-list-heading">
              <h2>Events</h2>
              <span>{events.filter((item) => item.publicationStatus === 'PUBLISHED').length} published · {events.filter((item) => item.publicationStatus === 'DRAFT').length} drafts</span>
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
                  {events.filter((item) => `${item.title} ${item.description} ${item.category} ${item.location} ${item.publicationStatus}`.toLowerCase().includes(search)).map((item) => (
                    <tr key={item.id}>
                      <td>{item.title}</td>
                      <td>{item.category}</td>
                      <td>{new Date(item.startsAt).toLocaleString()}</td>
                      <td>{item.location}</td>
                      <td><span className={`status-pill ${item.publicationStatus.toLowerCase()}`}>{item.publicationStatus}</span></td>
                      <td>
                        <div className="event-row-actions">
                          <button type="button" aria-label={`Edit ${item.title}`} onClick={() => editEvent(item)}><Icon name="edit" size={13} /></button>
                          {item.publicationStatus !== 'ARCHIVED' && <button type="button" className="danger" aria-label={`Archive ${item.title}`} onClick={() => archiveEvent(item)}><Icon name="circleX" size={13} /></button>}
                        </div>
                      </td>
                    </tr>
                  ))}
                  {!loading && events.filter((item) => `${item.title} ${item.description} ${item.category} ${item.location} ${item.publicationStatus}`.toLowerCase().includes(search)).length === 0 && <tr><td colSpan="6">No matching events.</td></tr>}
                </tbody>
              </table>
            </div>
            <div className="announce-table-footer">
              <span>{loading ? 'Loading events…' : `Showing ${events.length} events`}</span>
            </div>
          </section>
        </div>
      </section>
    </main>
  )
}

function ProfileSecurity({ onNavigate }) {
  const [fullName, setFullName] = useState('')
  const [email, setEmail] = useState('')
  const [adminId, setAdminId] = useState('')
  const [lastLoginAt, setLastLoginAt] = useState(null)
  const [passwords, setPasswords] = useState({ current: '', next: '', confirm: '' })
  const [visible, setVisible] = useState({ current: false, next: false, confirm: false })
  const [error, setError] = useState('')
  const [notice, setNotice] = useState('')
  const [saving, setSaving] = useState(false)

  useEffect(() => {
    apiRequest('/api/admin/auth/me')
      .then(({ data }) => {
        setFullName(data.name)
        setEmail(data.email)
        setAdminId(data.id)
        setLastLoginAt(data.lastLoginAt)
      })
      .catch((loadError) => setError(loadError.message))
  }, [])

  function updatePassword(key, value) {
    setPasswords((state) => ({ ...state, [key]: value }))
  }

  function toggleVisible(key) {
    setVisible((state) => ({ ...state, [key]: !state[key] }))
  }

  async function saveProfile() {
    setError('')
    setNotice('')
    if (passwords.next !== passwords.confirm) {
      setError('New password and confirmation do not match.')
      return
    }

    setSaving(true)
    try {
      const body = { name: fullName.trim(), email: email.trim() }
      if (passwords.next) {
        body.currentPassword = passwords.current
        body.newPassword = passwords.next
      }
      const { data } = await apiRequest('/api/admin/auth/profile', { method: 'PATCH', body })
      const session = getAdminSession()
      saveAdminSession({ ...session, admin: data })
      setFullName(data.name)
      setEmail(data.email)
      setPasswords({ current: '', next: '', confirm: '' })
      setNotice('Profile changes saved.')
    } catch (saveError) {
      setError(saveError.message)
    } finally {
      setSaving(false)
    }
  }

  const initials = fullName
    .split(' ')
    .map((part) => part[0])
    .join('')
    .slice(0, 2)
    .toUpperCase()

  function renderPasswordInput(field, label, placeholder) {
    return (
      <label className="announce-field" key={field}>
        <span>{label}</span>
        <div className="input-wrap">
          <input
            type={visible[field] ? 'text' : 'password'}
            value={passwords[field]}
            onChange={(event) => updatePassword(field, event.target.value)}
            placeholder={placeholder}
          />
          <button
            type="button"
            className="eye-button"
            onClick={() => toggleVisible(field)}
            aria-label={visible[field] ? `Hide ${label.toLowerCase()}` : `Show ${label.toLowerCase()}`}
          >
            <EyeIcon hidden={!visible[field]} />
          </button>
        </div>
      </label>
    )
  }

  return (
    <main className="dashboard-shell">
      <Sidebar activePath="/profile" onNavigate={onNavigate} />
      <section className="dashboard-content">
        <DashboardHeader section="Profile & Security" onNavigate={onNavigate} searchable={false} />

        <div className="dashboard-main profile-main">
          <div className="announce-heading">
            <div>
              <h1>Admin Profile & Security Settings</h1>
              <p>Manage your administrator identity and keep your account secure.</p>
            </div>
          </div>

          <div className="profile-grid">
            <section className="profile-card">
              <h2>Profile Details</h2>
              <p className="profile-card-subtitle">Your identity across the Campus Medresa portal.</p>

              <div className="profile-identity">
                <div className="profile-avatar-large">
                  {initials || 'AD'}
                </div>
                <p className="upload-note">Profile images are not supported by the current API.</p>
              </div>

              <label className="announce-field">
                <span>Full Name</span>
                <input value={fullName} onChange={(event) => setFullName(event.target.value)} />
              </label>

              <label className="announce-field">
                <span>Email Address</span>
                <input type="email" value={email} onChange={(event) => setEmail(event.target.value)} />
              </label>

              <label className="announce-field">
                <span>Role</span>
                <div className="input-with-icon">
                  <input readOnly value="Super Administrator — Read/Write Access" />
                  <Icon name="lock" size={14} />
                </div>
              </label>
              <p className="field-note">Your role is managed by the Campus Medresa system owner.</p>
            </section>

            <section className="profile-card">
              <h2>Security & Password</h2>
              <p className="profile-card-subtitle">Choose a strong password to protect portal access.</p>

              {renderPasswordInput('current', 'Current password', '••••••••')}
              {renderPasswordInput('next', 'New password', 'Enter new password')}
              <p className="field-note">Use at least 12 characters. Your current password is required to change it.</p>
              {renderPasswordInput('confirm', 'Confirm new password', 'Re-enter new password')}

              <div className="security-info">
                <Icon name="shield" size={16} />
                <span>Leave password fields blank to keep your current password. Password changes require your current password.</span>
              </div>
            </section>
          </div>

          <section className="profile-save-card">
            <div>
              <strong>Keep your account up to date</strong>
              <p>Changes apply to your administrator account only.</p>
            </div>
            <button className="announce-publish" type="button" disabled={saving} onClick={saveProfile}>
              {saving ? 'Saving…' : 'Save Profile Changes'}
            </button>
          </section>
          {error && <p className="form-error" role="alert">{error}</p>}
          {notice && <p className="form-notice" role="status">{notice}</p>}

          <div className="profile-status-row">
            <span className="status-pill">Account active</span>
            <span>Administrator ID: {adminId || '—'}</span>
            <span>Last sign in: {lastLoginAt ? new Date(lastLoginAt).toLocaleString() : '—'}</span>
          </div>
        </div>
      </section>
    </main>
  )
}

function AccessRequests({ onNavigate }) {
  const [requests, setRequests] = useState([])
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState('')
  const [notice, setNotice] = useState('')
  const [invitation, setInvitation] = useState(null)
  const [busyId, setBusyId] = useState(null)

  async function loadRequests() {
    const response = await apiRequest('/api/admin/auth/access-requests')
    setRequests(response.data)
  }

  useEffect(() => {
    let active = true
    apiRequest('/api/admin/auth/access-requests')
      .then((response) => { if (active) setRequests(response.data) })
      .catch((loadError) => { if (active) setError(loadError.message) })
      .finally(() => { if (active) setLoading(false) })
    return () => { active = false }
  }, [])

  async function approve(item) {
    setBusyId(item.id)
    setError('')
    setNotice('')
    try {
      const response = await apiRequest(`/api/admin/auth/access-requests/${item.id}/approve`, { method: 'POST', body: {} })
      setInvitation({ ...response.data, email: item.email })
      setNotice(`Invitation created for ${item.email}. Share the link below with the applicant.`)
      await loadRequests()
    } catch (approveError) {
      setError(approveError.message)
    } finally {
      setBusyId(null)
    }
  }

  async function reject(item) {
    const reviewNotes = window.prompt(`Reason for rejecting ${item.email}? (optional)`)
    if (reviewNotes === null) return
    setBusyId(item.id)
    setError('')
    setNotice('')
    try {
      await apiRequest(`/api/admin/auth/access-requests/${item.id}/reject`, { method: 'POST', body: { reviewNotes } })
      setNotice('Access request rejected.')
      await loadRequests()
    } catch (rejectError) {
      setError(rejectError.message)
    } finally {
      setBusyId(null)
    }
  }

  const invitationUrl = invitation
    ? `${window.location.origin}/register?token=${invitation.invitationToken}`
    : ''

  async function copyInvitation() {
    try {
      await navigator.clipboard.writeText(invitationUrl)
      setNotice('Invitation link copied.')
    } catch {
      setError('Could not copy the link. Select and copy it manually.')
    }
  }

  const pendingCount = requests.filter((item) => item.status === 'PENDING').length

  function invitationLabel(item) {
    if (!item.invitation) return '—'
    if (item.invitation.acceptedAt) return 'Accepted'
    if (item.invitation.revokedAt) return 'Revoked'
    if (new Date(item.invitation.expiresAt) < new Date()) return 'Expired'
    return 'Invited'
  }

  return (
    <main className="dashboard-shell">
      <Sidebar activePath="/access-requests" onNavigate={onNavigate} />
      <section className="dashboard-content">
        <DashboardHeader section="Admin Access Requests" onNavigate={onNavigate} searchable={false} />

        <div className="dashboard-main">
          <div className="announce-heading">
            <div>
              <h1>Administrator Access Requests</h1>
              <p>Review requests and issue secure invitation links for new administrators.</p>
            </div>
            <span className="date-chip"><Icon name="lock" size={15} /> {pendingCount} pending</span>
          </div>

          {invitation && (
            <section className="announce-card">
              <div className="announce-field">
                <span>Invitation link for {invitation.email}</span>
                <input readOnly value={invitationUrl} onFocus={(event) => event.target.select()} />
                <small>Expires {new Date(invitation.expiresAt).toLocaleString()}. This link is shown once and is single-use.</small>
              </div>
              <div className="announce-actions">
                <button className="announce-publish" type="button" onClick={copyInvitation}>Copy Invitation Link</button>
                <button className="announce-draft" type="button" onClick={() => setInvitation(null)}>Dismiss</button>
              </div>
            </section>
          )}

          {error && <p className="form-error" role="alert">{error}</p>}
          {notice && <p className="form-notice" role="status">{notice}</p>}

          <section className="announce-list-card">
            <div className="announce-list-heading">
              <h2>Requests</h2>
              <span>{requests.length} total</span>
            </div>
            <div className="table-wrap">
              <table>
                <thead>
                  <tr>
                    <th>Applicant</th>
                    <th>Email</th>
                    <th>Requested</th>
                    <th>Status</th>
                    <th>Invitation</th>
                    <th>Actions</th>
                  </tr>
                </thead>
                <tbody>
                  {requests.map((item) => (
                    <tr key={item.id}>
                      <td>
                        {item.name}
                        {item.reason && <div className="tracks-note">{item.reason}</div>}
                      </td>
                      <td>{item.email}</td>
                      <td>{new Date(item.requestedAt).toLocaleDateString()}</td>
                      <td><span className={`status-pill ${item.status.toLowerCase()}`}>{item.status}</span></td>
                      <td>{invitationLabel(item)}</td>
                      <td>
                        <div className="row-actions">
                          {item.status === 'PENDING' && (
                            <>
                              <button type="button" disabled={busyId === item.id} aria-label={`Approve ${item.email}`} onClick={() => approve(item)}><Icon name="check" size={13} /></button>
                              <button type="button" className="danger" disabled={busyId === item.id} aria-label={`Reject ${item.email}`} onClick={() => reject(item)}><Icon name="circleX" size={13} /></button>
                            </>
                          )}
                        </div>
                      </td>
                    </tr>
                  ))}
                  {!loading && requests.length === 0 && <tr><td colSpan="6">No access requests yet.</td></tr>}
                </tbody>
              </table>
            </div>
            <div className="announce-table-footer">
              <span>{loading ? 'Loading requests…' : `Showing ${requests.length} requests`}</span>
            </div>
          </section>
        </div>
      </section>
    </main>
  )
}

function App() {
  const [path, setPath] = useState(window.location.pathname)
  const [adminSession, setAdminSession] = useState(getAdminSession)
  const invitationToken = new URLSearchParams(window.location.search).get('token') || ''

  async function login(credentials) {
    const response = await apiRequest('/api/admin/auth/login', {
      method: 'POST',
      body: credentials,
    })
    saveAdminSession(response.data)
    setAdminSession(response.data)
    navigate('/dashboard')
  }

  async function registerAdmin(payload) {
    await apiRequest('/api/admin/auth/access-requests', {
      method: 'POST',
      body: payload,
    })
  }

  async function acceptInvitation(payload) {
    const response = await apiRequest('/api/admin/auth/invitations/accept', {
      method: 'POST',
      body: payload,
    })
    saveAdminSession(response.data)
    setAdminSession(response.data)
    navigate('/dashboard')
  }

  function navigate(nextPath) {
    if (nextPath === '/login') {
      clearAdminSession()
      setAdminSession(null)
    }
    window.history.pushState({}, '', nextPath)
    setPath(nextPath)
  }

  useEffect(() => {
    function handlePopState() {
      setPath(window.location.pathname)
    }

    window.addEventListener('popstate', handlePopState)
    return () => window.removeEventListener('popstate', handlePopState)
  }, [])

  useEffect(() => {
    function handleExpiredSession() {
      clearAdminSession()
      setAdminSession(null)
      window.history.replaceState({}, '', '/login')
      setPath('/login')
    }

    window.addEventListener('medaris-admin-session-expired', handleExpiredSession)
    return () => window.removeEventListener('medaris-admin-session-expired', handleExpiredSession)
  }, [])

  const resolvedPath = adminSession
    ? ['/', '/login', '/register'].includes(path) ? '/dashboard' : path
    : path === '/register' ? '/register' : '/login'

  useEffect(() => {
    if (resolvedPath !== path) window.history.replaceState({}, '', resolvedPath)
  }, [path, resolvedPath])

  if (!adminSession && resolvedPath !== '/register') {
    return (
      <main className="page-shell">
        <section className="auth-stage">
          <div className="stage-panel"><AuthCard mode="signin" onLogin={login} onNavigate={navigate} /></div>
        </section>
      </main>
    )
  }

  if (resolvedPath === '/dashboard') {
    return <Dashboard onNavigate={navigate} />
  }

  if (resolvedPath === '/announcements') {
    return <AnnounceManager onNavigate={navigate} />
  }

  if (resolvedPath === '/kitabs') {
    return <KitabsMedia onNavigate={navigate} />
  }

  if (resolvedPath === '/events') {
    return <EventsManager onNavigate={navigate} />
  }

  if (resolvedPath === '/profile') {
    return <ProfileSecurity onNavigate={navigate} />
  }

  if (resolvedPath === '/access-requests') {
    return <AccessRequests onNavigate={navigate} />
  }

  const mode = resolvedPath === '/register' ? 'register' : 'signin'

  return (
    <main className="page-shell">
      <section className={`auth-stage ${mode}`}>
        <div className="stage-panel">
          <AuthCard
            mode={mode}
            invitationToken={invitationToken}
            onLogin={login}
            onRegister={registerAdmin}
            onAcceptInvitation={acceptInvitation}
            onNavigate={navigate}
          />
        </div>
      </section>
    </main>
  )
}

export default App
