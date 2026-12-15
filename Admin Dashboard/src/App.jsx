import { useEffect, useState } from 'react'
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

function PasswordField({ id, label, placeholder, compact }) {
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

function AuthCard({ mode, onModeChange }) {
  const isRegister = mode === 'register'

  return (
    <div className="card-shell">
      <main className="auth-card">
        <BrandMark />
        <h1>{isRegister ? 'Create Admin Account' : 'Admin Portal Sign In'}</h1>
        <p className="subtitle">
          {isRegister
            ? 'Register a new administrator profile to manage system content.'
            : 'Enter your admin email and credentials to manage campus portals.'}
        </p>

        <form onSubmit={(event) => event.preventDefault()}>
          {isRegister && (
            <label className="field" htmlFor="full-name">
              <span className="field-label">Full Name</span>
              <input id="full-name" type="text" placeholder="Enter your name" />
            </label>
          )}

          <label className="field" htmlFor="email">
            <span className="field-label">{isRegister ? 'Admin Email' : 'Email address'}</span>
            <input
              id="email"
              type="email"
              placeholder={isRegister ? 'admin@medersa.edu' : 'admin@medersa.edu'}
              defaultValue={isRegister ? '' : ''}
            />
          </label>

          {isRegister ? (
            <>
              <PasswordField id="create-password" label="Create Password" placeholder="8+ characters" compact />
              <p className="password-tip">Use at least 8 characters, including a number.</p>
              <PasswordField id="confirm-password" label="Confirm Password" placeholder="••••••••••" compact />
            </>
          ) : (
            <>
              <PasswordField id="password" label="Password" placeholder="••••••••" />
              <a className="forgot-link" href="#forgot-password">Forgot password?</a>
            </>
          )}

          <button
            className="primary-button"
            type="submit"
            onClick={() => {
              if (!isRegister) onModeChange('/dashboard')
            }}
          >
            {isRegister ? 'Complete Registration' : 'Sign in to Dashboard'}
          </button>
        </form>

        <p className="account-link">
          {isRegister ? 'Already have an account?' : 'Don’t have an admin account?'}{' '}
          <button
            type="button"
            onClick={() => onModeChange(isRegister ? '/login' : '/register')}
          >
            {isRegister ? 'Sign In' : 'Sign Up'}
          </button>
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

function Sidebar({ activePath, onNavigate }) {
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

      <button className="logout-button" type="button" onClick={() => onNavigate('/login')}>
        <Icon name="logout" size={16} />
        <span>Log Out</span>
      </button>

      <div className="sidebar-footer">Campus Medresa &nbsp;/&nbsp; Admin v1.0</div>
    </aside>
  )
}

function DashboardHeader({ section }) {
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
          <span>Admin User (ST-001)</span>
          <span className="profile-caret">⌄</span>
        </button>
      </div>
    </header>
  )
}

function Dashboard({ onNavigate }) {
  const stats = [
    ['clock', 'Total Active Kitabs', '3', 'Kitabs online', 'PDF & Audio synced'],
    ['megaphone', 'Published Announcements', '5', 'Active announcements', 'Last posted 19 Oct'],
    ['calendar', 'Upcoming Events', '4', 'Events scheduled', 'This week (19-25 Oct)'],
  ]

  const activities = [
    ['Announcement published', 'Admin User · ST-001', 'Announcements', '19 Oct 2026, 09:42'],
    ['Audio tracks uploaded', 'Admin User · ST-001', 'Kitabs & Media', '19 Oct 2026, 09:18'],
    ['Event created', 'Admin User · ST-001', 'Events Manager', '19 Oct 2026, 08:55'],
    ['Kitab updated', 'Admin User · ST-001', 'Kitabs & Media', '18 Oct 2026, 16:30'],
    ['Announcement archived', 'Admin User · ST-001', 'Announcements', '18 Oct 2026, 14:17'],
  ]

  return (
    <main className="dashboard-shell">
      <Sidebar activePath="/dashboard" onNavigate={onNavigate} />
      <section className="dashboard-content">
        <DashboardHeader section="Dashboard Overview" />

        <div className="dashboard-main">
          <div className="welcome-row">
            <div>
              <h1>Assalamu alaikum, Admin</h1>
              <p>Manage announcements, digital kitabs, audio tracks, and campus events.</p>
            </div>
            <div className="date-chip"><Icon name="calendar" size={15} /> Monday, 19 Oct 2026</div>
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
            <button type="button"><span className="action-plus"><Icon name="plus" size={16} /></span><span>Post Announcement</span><Icon name="arrowUpRight" size={15} /></button>
            <button type="button"><span className="action-plus"><Icon name="plus" size={16} /></span><span>Upload New Kitab</span><Icon name="arrowUpRight" size={15} /></button>
            <button type="button"><span className="action-plus"><Icon name="plus" size={16} /></span><span>Create Event</span><Icon name="arrowUpRight" size={15} /></button>
          </div>

          <section className="activity-card">
            <div className="activity-heading">
              <h2>Recent System Activity</h2>
              <button type="button">Latest changes across your portal</button>
            </div>
            <div className="table-wrap">
              <table>
                <thead><tr><th>Action Type</th><th>Admin User</th><th>Target Module</th><th>Timestamp</th><th>Status</th></tr></thead>
                <tbody>
                  {activities.map(([action, user, module, time]) => (
                    <tr key={action}><td>{action}</td><td>{user}</td><td>{module}</td><td>{time}</td><td><span className="status-pill">Success</span></td></tr>
                  ))}
                </tbody>
              </table>
            </div>
            <div className="table-footer"><span>Showing 5 of 24 activities</span><div><button type="button" aria-label="Previous page">‹</button><strong>1</strong><button type="button" aria-label="Next page">›</button></div></div>
          </section>
        </div>

        <footer className="dashboard-footer">
          <span><i><Icon name="circleCheck" size={12} /></i> All systems operational.</span>
          <span>Last synced today at 09:45 · All times in campus local time</span>
        </footer>
      </section>
    </main>
  )
}

const audienceOptions = ['All Students', 'Qirat Program Only']

const existingAnnouncements = [
  ['Lesson 03 PDF and audio are now available', 'Qirat Program Only', '19 Oct 2026', 'Active'],
  ['Tuesday class moved to Room B-204', 'Qirat Program Only', '19 Oct 2026', 'Active'],
  ['Library study hours extended this week', 'All Students', '18 Oct 2026', 'Active'],
  ['Register for the campus Muhadera', 'All Students', '17 Oct 2026', 'Active'],
  ['Qirat practice circle: weekly schedule', 'Qirat Program Only', '16 Oct 2026', 'Active'],
  ['Welcome week orientation materials', 'All Students', '12 Oct 2026', 'Archived'],
]

function AnnounceManager({ onNavigate }) {
  const [title, setTitle] = useState('')
  const [audience, setAudience] = useState(audienceOptions[0])
  const [body, setBody] = useState('')

  return (
    <main className="dashboard-shell">
      <Sidebar activePath="/announcements" onNavigate={onNavigate} />
      <section className="dashboard-content">
        <DashboardHeader section="Announce Manager" />

        <div className="dashboard-main announce-main">
          <div className="announce-heading">
            <div>
              <h1>Qirat Announcements</h1>
              <p>Keep students informed with timely program updates.</p>
            </div>
            <button className="announce-create" type="button">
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
                <span>Target Audience</span>
                <select value={audience} onChange={(event) => setAudience(event.target.value)}>
                  {audienceOptions.map((option) => (
                    <option key={option}>{option}</option>
                  ))}
                </select>
                <small>Audience options: All Students · Qirat Program Only</small>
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
              <button className="announce-publish" type="button">Publish Announcement</button>
              <button className="announce-draft" type="button">Save as Draft</button>
              <span className="announce-note">Visible to your selected audience after publishing</span>
            </div>
          </section>

          <section className="announce-list-card">
            <div className="announce-list-heading">
              <h2>Existing Announcements</h2>
              <span>5 active · 1 archived</span>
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
                  {existingAnnouncements.map(([announcementTitle, target, date, status]) => (
                    <tr key={`${announcementTitle}-${date}`}>
                      <td>{announcementTitle}</td>
                      <td>{target}</td>
                      <td>{date}</td>
                      <td>
                        <span className={`status-pill ${status.toLowerCase()}`}>{status}</span>
                      </td>
                      <td>
                        <div className="row-actions">
                          <button type="button" aria-label={`Edit ${announcementTitle}`}><Icon name="edit" size={13} /></button>
                          <button type="button" className="danger" aria-label={`Delete ${announcementTitle}`}><Icon name="trash" size={13} /></button>
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
            <div className="announce-table-footer">
              <span>Showing all 6 announcements</span>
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

const initialLessons = [
  { title: 'Lesson 01', file: 'tuhfat_lesson_01.mp3', duration: '18:42', size: '17.1 MB' },
  { title: 'Lesson 02', file: 'tuhfat_lesson_02.mp3', duration: '24:15', size: '22.2 MB' },
  { title: 'Lesson 03', file: 'tuhfat_lesson_03.mp3', duration: '21:08', size: '19.3 MB' },
]

const currentKitabs = [
  ['Tuhfat al-Atfal', '32 pages', '3 MP3 tracks', '4.8 MB'],
  ['Al-Jazariyyah', '48 pages', '8 MP3 tracks', '6.2 MB'],
  ['Qaida Noorania', '64 pages', '12 MP3 tracks', '8.4 MB'],
]

function KitabsMedia({ onNavigate }) {
  const [kitabName, setKitabName] = useState('Tuhfat al-Atfal')
  const [description, setDescription] = useState('An introductory tajwid text covering the foundations of correct Qur’an recitation.')
  const [pdfName, setPdfName] = useState('tuhfat_al_atfal.pdf')
  const [lessons, setLessons] = useState(initialLessons)

  function addLesson() {
    const number = String(lessons.length + 1).padStart(2, '0')
    setLessons((list) => [...list, { title: `Lesson ${number}`, file: '', duration: '--:--', size: 'No file' }])
  }

  function removeLesson(index) {
    setLessons((list) => list.filter((_, position) => position !== index))
  }

  function chooseLessonFile(index, file) {
    if (!file) return
    setLessons((list) => list.map((lesson, position) => (
      position === index
        ? { ...lesson, file: file.name, size: `${(file.size / (1024 * 1024)).toFixed(1)} MB` }
        : lesson
    )))
  }

  return (
    <main className="dashboard-shell">
      <Sidebar activePath="/kitabs" onNavigate={onNavigate} />
      <section className="dashboard-content">
        <DashboardHeader section="Kitabs & Media" />

        <div className="dashboard-main kitabs-main">
          <div className="announce-heading">
            <div>
              <h1>Kitab Repository & Media Management</h1>
              <p>Organize digital texts and their companion lesson recordings.</p>
            </div>
            <button className="announce-create" type="button">
              <Icon name="plus" size={15} /> Upload New Kitab
            </button>
          </div>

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
                    <strong>Upload Kitab PDF (Max 50MB)</strong>
                    <p>Drag and drop a PDF, or choose a file</p>
                    {pdfName && (
                      <small><Icon name="check" size={11} /> {pdfName} · 4.8 MB · PDF ready</small>
                    )}
                  </div>
                  <label className="choose-button">
                    Choose PDF
                    <input
                      type="file"
                      accept="application/pdf"
                      onChange={(event) => setPdfName(event.target.files[0]?.name || pdfName)}
                    />
                  </label>
                </div>

                <button className="announce-publish kitab-save" type="button">Save and Publish Kitab</button>
              </div>

              <div className="kitab-form-right">
                <div className="tracks-heading">
                  <strong>Lesson audio tracks</strong>
                  <span>{lessons.length} files attached</span>
                </div>
                <p className="tracks-note">Attach an MP3 to each lesson. Files are played in lesson order.</p>

                <div className="lesson-list">
                  {lessons.map((lesson, index) => (
                    <div className="lesson-row" key={`${lesson.title}-${index}`}>
                      <span className="lesson-icon"><Icon name="music" size={14} /></span>
                      <div className="lesson-info">
                        <strong>{lesson.title}</strong>
                        <span>{lesson.file || 'No file selected'}</span>
                      </div>
                      <div className="lesson-meta">
                        <span>{lesson.duration}</span>
                        <span>{lesson.size}</span>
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

                <p className="tracks-footer">PDF and audio will be available to students together.</p>
              </div>
            </div>
          </section>

          <section className="announce-list-card">
            <div className="announce-list-heading">
              <h2>Current Kitabs</h2>
              <span>3 Kitabs online · PDF & Audio synced</span>
            </div>
            <div className="table-wrap">
              <table>
                <thead>
                  <tr>
                    <th>Kitab Title</th>
                    <th>Page Count</th>
                    <th>Attached Audio Tracks</th>
                    <th>File Size</th>
                    <th>Actions</th>
                  </tr>
                </thead>
                <tbody>
                  {currentKitabs.map(([title, pages, tracks, size]) => (
                    <tr key={title}>
                      <td>{title}</td>
                      <td>{pages}</td>
                      <td>{tracks}</td>
                      <td>{size}</td>
                      <td>
                        <div className="kitab-row-actions">
                          <button className="manage-files" type="button">Manage Files</button>
                          <button className="danger" type="button" aria-label={`Delete ${title}`}><Icon name="trash" size={13} /></button>
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
            <div className="announce-table-footer">
              <span>Showing all 3 kitabs · File size refers to PDF</span>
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

const eventTypes = ['Muhadera', 'Welcome Program', 'Farewell / Graduation', 'General Campus']

const scheduledEvents = [
  ['New Student Welcome Gathering', 'Welcome Program', '19 Oct · 10:00–11:30', 'Main Hall'],
  ['Muhadera: Adab of Learning', 'Muhadera', '21 Oct · 16:00–17:30', 'Main Hall'],
  ['Campus Service & Reflection', 'General Campus', '23 Oct · 14:00–15:00', 'Room B-204'],
  ['Qirat Cohort Graduation', 'Farewell / Graduation', '25 Oct · 11:00–13:00', 'Mesjid Hall'],
]

function EventsManager({ onNavigate }) {
  const [eventTitle, setEventTitle] = useState('Muhadera: Adab of Learning')
  const [eventType, setEventType] = useState(eventTypes[0])
  const [startDate, setStartDate] = useState('2026-10-21')
  const [startTime, setStartTime] = useState('16:00')
  const [endTime, setEndTime] = useState('17:30')
  const [location, setLocation] = useState('Main Hall')
  const [description, setDescription] = useState('A campus talk on etiquette, intention, and the adab of learning.')
  const [organizer, setOrganizer] = useState('Campus Medresa Student Affairs')

  return (
    <main className="dashboard-shell">
      <Sidebar activePath="/events" onNavigate={onNavigate} />
      <section className="dashboard-content">
        <DashboardHeader section="Events Manager" />

        <div className="dashboard-main events-main">
          <div className="announce-heading">
            <div>
              <h1>Campus & Mesjid Events</h1>
              <p>Bring the community together. Plan and publish upcoming events.</p>
            </div>
            <button className="announce-create" type="button">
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
                    <option key={type}>{type}</option>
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
              <label className="announce-field">
                <span>Organizer Information</span>
                <input value={organizer} onChange={(event) => setOrganizer(event.target.value)} />
              </label>
            </div>

            <div className="announce-actions">
              <button className="announce-publish" type="button">Publish Event</button>
              <span className="announce-note">Published events appear in the student campus calendar.</span>
            </div>
          </section>

          <section className="announce-list-card">
            <div className="announce-list-heading">
              <h2>Scheduled Events</h2>
              <span>4 events · 19–25 Oct 2026</span>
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
                  {scheduledEvents.map(([title, type, dateTime, place]) => (
                    <tr key={title}>
                      <td>{title}</td>
                      <td>{type}</td>
                      <td>{dateTime}</td>
                      <td>{place}</td>
                      <td><span className="status-pill">Scheduled</span></td>
                      <td>
                        <div className="event-row-actions">
                          <button type="button" aria-label={`Edit ${title}`}><Icon name="edit" size={13} /></button>
                          <button type="button" className="danger" aria-label={`Cancel ${title}`}><Icon name="circleX" size={13} /></button>
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
            <div className="announce-table-footer">
              <span>Showing all 4 scheduled events · Campus local time</span>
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

function ProfileSecurity({ onNavigate }) {
  const [fullName, setFullName] = useState('Admin User')
  const [email, setEmail] = useState('admin@medresa.edu')
  const [photoUrl, setPhotoUrl] = useState('')
  const [passwords, setPasswords] = useState({ current: '', next: '', confirm: '' })
  const [visible, setVisible] = useState({ current: false, next: false, confirm: false })

  function updatePassword(key, value) {
    setPasswords((state) => ({ ...state, [key]: value }))
  }

  function toggleVisible(key) {
    setVisible((state) => ({ ...state, [key]: !state[key] }))
  }

  function choosePhoto(file) {
    if (!file) return
    setPhotoUrl(URL.createObjectURL(file))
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
        <DashboardHeader section="Profile & Security" />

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
                  {photoUrl ? <img src={photoUrl} alt="" className="profile-avatar-img" /> : initials}
                </div>
                <div>
                  <label className="upload-photo">
                    <Icon name="upload" size={12} /> Upload new photo
                    <input
                      type="file"
                      accept="image/jpeg,image/png"
                      onChange={(event) => choosePhoto(event.target.files[0])}
                    />
                  </label>
                  <p className="upload-note">JPG or PNG · Maximum size 2 MB</p>
                </div>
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
              <p className="field-note">At least 8 characters with a number and a symbol.</p>
              {renderPasswordInput('confirm', 'Confirm new password', 'Re-enter new password')}

              <div className="security-info">
                <Icon name="shield" size={16} />
                <span>Leave password fields blank to keep your current password. You’ll be asked to sign in again after changing it.</span>
              </div>
            </section>
          </div>

          <section className="profile-save-card">
            <div>
              <strong>Keep your account up to date</strong>
              <p>Changes apply to your administrator account only.</p>
            </div>
            <button className="announce-publish" type="button">Save Profile Changes</button>
          </section>

          <div className="profile-status-row">
            <span className="status-pill">Account active</span>
            <span>Administrator ID: ST-001</span>
            <span>Last sign in: 19 Oct 2026, 08:30</span>
          </div>
        </div>
      </section>
    </main>
  )
}

function App() {
  const [path, setPath] = useState(window.location.pathname)

  function navigate(nextPath) {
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

  if (path === '/dashboard') {
    return <Dashboard onNavigate={navigate} />
  }

  if (path === '/announcements') {
    return <AnnounceManager onNavigate={navigate} />
  }

  if (path === '/kitabs') {
    return <KitabsMedia onNavigate={navigate} />
  }

  if (path === '/events') {
    return <EventsManager onNavigate={navigate} />
  }

  if (path === '/profile') {
    return <ProfileSecurity onNavigate={navigate} />
  }

  const mode = path === '/register' ? 'register' : 'signin'

  return (
    <main className="page-shell">
      <section className={`auth-stage ${mode}`}>
        <div className="stage-panel">
          <AuthCard mode={mode} onModeChange={navigate} />
        </div>
      </section>
    </main>
  )
}

export default App
