const test = require('node:test');
const assert = require('node:assert/strict');
const bcrypt = require('bcryptjs');
const { Pool } = require('pg');

process.env.JWT_ACCESS_SECRET = 'events-profiles-test-secret';

const app = require('../src/app');

const pool = new Pool({
  connectionString: process.env.DATABASE_URL || 'postgresql://postgres:postgres@localhost:5433/medresa',
});

let server;
let baseUrl;
let adminId;
let accessToken;
let testPasswordHash;
let eventId;
let installationSecret;
let dashboardAnnouncementId;

async function request(path, options = {}) {
  const response = await fetch(`${baseUrl}${path}`, {
    ...options,
    headers: {
      'content-type': 'application/json',
      ...(options.headers || {}),
    },
  });
  const text = await response.text();
  return { response, body: text ? JSON.parse(text) : null };
}

test.before(async () => {
  testPasswordHash = await bcrypt.hash('Events-test-password-2026', 12);
  const existing = await pool.query(
    'SELECT id FROM admin_users WHERE email = $1',
    ['events.test@example.test'],
  );

  if (existing.rows.length) {
    adminId = existing.rows[0].id;
    await pool.query(
      'UPDATE admin_users SET password_hash = $1, is_active = true WHERE id = $2',
      [testPasswordHash, adminId],
    );
  } else {
    const inserted = await pool.query(
      `INSERT INTO admin_users (name, email, password_hash, is_active)
       VALUES ('Events Test Admin', 'events.test@example.test', $1, true) RETURNING id`,
      [testPasswordHash],
    );
    adminId = inserted.rows[0].id;
  }

  server = app.listen(0);
  await new Promise((resolve) => server.once('listening', resolve));
  baseUrl = `http://127.0.0.1:${server.address().port}`;

  const login = await request('/api/admin/auth/login', {
    method: 'POST',
    body: JSON.stringify({
      email: 'events.test@example.test',
      password: 'Events-test-password-2026',
    }),
  });

  assert.equal(login.response.status, 200);
  accessToken = login.body.data.accessToken;
});

test.after(async () => {
  if (dashboardAnnouncementId) {
    await pool.query('DELETE FROM announcements WHERE id = $1', [dashboardAnnouncementId]).catch(() => {});
  }

  if (eventId) {
    await pool.query('DELETE FROM notifications WHERE event_id = $1', [eventId]).catch(() => {});
    await pool.query('DELETE FROM events WHERE id = $1', [eventId]).catch(() => {});
  }

  await pool.query(
    'DELETE FROM device_installations WHERE installation_uuid = $1',
    ['00000000-0000-4000-8000-000000000002'],
  ).catch(() => {});

  if (adminId) {
    await pool.query(
      'UPDATE admin_users SET password_hash = $1, is_active = true WHERE id = $2',
      [testPasswordHash, adminId],
    );
  }

  if (server) await new Promise((resolve) => server.close(resolve));
  await pool.end();
});

test('event create, update, publish, filter, archive flow', async () => {
  const unauthorized = await request('/api/admin/events', {
    method: 'POST',
    body: JSON.stringify({ title: 'Unauthorized', description: 'Body', location: 'Campus', category: 'GENERAL', startsAt: '2027-01-01T08:00:00Z', endsAt: '2027-01-01T10:00:00Z' }),
  });
  assert.equal(unauthorized.response.status, 401);

  const created = await request('/api/admin/events', {
    method: 'POST',
    headers: { authorization: `Bearer ${accessToken}` },
    body: JSON.stringify({
      title: 'Fresh Students Welcome',
      description: 'Welcome program for new students.',
      location: 'Main Campus Hall',
      category: 'Welcome for Fresh Students',
      startsAt: '2027-01-01T08:00:00Z',
      endsAt: '2027-01-01T10:00:00Z',
    }),
  });

  assert.equal(created.response.status, 201);
  eventId = created.body.data.id;

  const adminList = await request('/api/admin/events/admin/all?status=DRAFT', {
    headers: { authorization: `Bearer ${accessToken}` },
  });
  assert.equal(adminList.response.status, 200);
  assert.equal(adminList.body.data.some((event) => event.id === eventId), true);

  const updated = await request(`/api/admin/events/${eventId}`, {
    method: 'PATCH',
    headers: { authorization: `Bearer ${accessToken}` },
    body: JSON.stringify({ location: 'Auditorium', description: 'Updated welcome program.' }),
  });
  assert.equal(updated.response.status, 200);

  const published = await request(`/api/admin/events/${eventId}/publish`, {
    method: 'POST',
    headers: { authorization: `Bearer ${accessToken}` },
    body: '{}',
  });
  assert.equal(published.response.status, 200);
  assert.equal(published.body.data.publicationStatus, 'PUBLISHED');

  const list = await request('/api/events?category=welcome&limit=20');
  assert.equal(list.response.status, 200);
  assert.equal(list.body.data.some((event) => event.id === eventId), true);

  const single = await request(`/api/events/${eventId}`);
  assert.equal(single.response.status, 200);

  const archived = await request(`/api/admin/events/${eventId}`, {
    method: 'DELETE',
    headers: { authorization: `Bearer ${accessToken}` },
  });
  assert.equal(archived.response.status, 200);
  assert.equal(archived.body.data.publicationStatus, 'ARCHIVED');
});

test('anonymous profile preferences support English and Amharic', async () => {
  const registered = await request('/api/notifications/installations/register', {
    method: 'POST',
    body: JSON.stringify({
      installationUuid: '00000000-0000-4000-8000-000000000002',
      platform: 'IOS',
      languageCode: 'en',
    }),
  });
  assert.equal(registered.response.status, 200);
  installationSecret = registered.body.data.installationSecret;
  assert.match(installationSecret, /^[a-f0-9]{64}$/);

  const storedSecret = await pool.query(
    'SELECT auth_token_hash FROM device_installations WHERE installation_uuid = $1',
    ['00000000-0000-4000-8000-000000000002'],
  );
  assert.notEqual(storedSecret.rows[0].auth_token_hash, installationSecret);
  assert.match(storedSecret.rows[0].auth_token_hash, /^[a-f0-9]{64}$/);

  const takeover = await request('/api/notifications/installations/register', {
    method: 'POST',
    body: JSON.stringify({
      installationUuid: '00000000-0000-4000-8000-000000000002',
      platform: 'ANDROID',
      pushToken: 'attacker-token',
      notificationEnabled: false,
    }),
  });
  assert.equal(takeover.response.status, 401);

  const unauthenticated = await request('/api/profiles?installationUuid=00000000-0000-4000-8000-000000000002');
  assert.equal(unauthenticated.response.status, 401);

  const unchanged = await pool.query(
    'SELECT push_token, notification_enabled FROM device_installations WHERE installation_uuid = $1',
    ['00000000-0000-4000-8000-000000000002'],
  );
  assert.equal(unchanged.rows[0].push_token, null);
  assert.equal(unchanged.rows[0].notification_enabled, true);

  const updated = await request('/api/profiles', {
    method: 'PATCH',
    headers: { authorization: `Bearer ${installationSecret}` },
    body: JSON.stringify({
      installationUuid: '00000000-0000-4000-8000-000000000002',
      profileName: 'Anonymous Student',
      languageCode: 'am',
      preferences: {
        notificationsEnabled: true,
        announcements: true,
        kitabs: false,
        events: true,
      },
    }),
  });

  assert.equal(updated.response.status, 200);
  assert.equal(updated.body.data.languageCode, 'am');
  assert.equal(updated.body.data.profileName, 'Anonymous Student');
  assert.equal(updated.body.data.preferences.kitabs, false);

  const profile = await request('/api/profiles?installationUuid=00000000-0000-4000-8000-000000000002', {
    headers: { authorization: `Bearer ${installationSecret}` },
  });
  assert.equal(profile.response.status, 200);
  assert.equal(profile.body.data.languageCode, 'am');

  const invalid = await request('/api/profiles', {
    method: 'PATCH',
    headers: { authorization: `Bearer ${installationSecret}` },
    body: JSON.stringify({ installationUuid: '00000000-0000-4000-8000-000000000002', languageCode: 'fr' }),
  });
  assert.equal(invalid.response.status, 400);
});

test('dashboard aggregates empty-safe sections and unread count', async () => {
  const inserted = await pool.query(
    `INSERT INTO announcements (title, body, category, publication_status, published_at, created_by_id)
     VALUES ('Dashboard security fixture', 'Public body', 'Test', 'PUBLISHED', now(), $1)
     RETURNING id`,
    [adminId],
  );
  dashboardAnnouncementId = inserted.rows[0].id;

  const anonymous = await request('/api/dashboard?installationUuid=00000000-0000-4000-8000-000000000002');
  assert.equal(anonymous.response.status, 401);

  const dashboard = await request('/api/dashboard?installationUuid=00000000-0000-4000-8000-000000000002', {
    headers: { authorization: `Bearer ${installationSecret}` },
  });
  assert.equal(dashboard.response.status, 200);
  assert.equal(Array.isArray(dashboard.body.data.latestAnnouncements), true);
  assert.equal(Array.isArray(dashboard.body.data.upcomingQiratSessions), true);
  assert.equal(Array.isArray(dashboard.body.data.upcomingEvents), true);
  assert.equal(Array.isArray(dashboard.body.data.relevantLearningMaterials), true);
  assert.equal(typeof dashboard.body.data.unreadNotificationCount, 'number');

  const fixture = dashboard.body.data.latestAnnouncements.find((item) => item.id === inserted.rows[0].id);
  assert.ok(fixture);
  assert.equal(fixture.createdBy.id, adminId);
  assert.deepEqual(Object.keys(fixture.createdBy).sort(), ['id', 'name']);
  assert.equal(JSON.stringify(dashboard.body).includes('passwordHash'), false);

  await pool.query('DELETE FROM announcements WHERE id = $1', [inserted.rows[0].id]);
  dashboardAnnouncementId = null;
});

test('administrator can read profile and change password with current credentials', async () => {
  const profile = await request('/api/admin/auth/me', {
    headers: { authorization: `Bearer ${accessToken}` },
  });
  assert.equal(profile.response.status, 200);
  assert.equal(profile.body.data.id, adminId);
  assert.equal(profile.body.data.email, 'events.test@example.test');
  assert.equal(JSON.stringify(profile.body).includes('passwordHash'), false);

  const invalidPassword = await request('/api/admin/auth/profile', {
    method: 'PATCH',
    headers: { authorization: `Bearer ${accessToken}` },
    body: JSON.stringify({ currentPassword: 'wrong-password', newPassword: 'Changed-test-password-2026' }),
  });
  assert.equal(invalidPassword.response.status, 400);

  const updated = await request('/api/admin/auth/profile', {
    method: 'PATCH',
    headers: { authorization: `Bearer ${accessToken}` },
    body: JSON.stringify({ currentPassword: 'Events-test-password-2026', newPassword: 'Changed-test-password-2026' }),
  });
  assert.equal(updated.response.status, 200);

  const login = await request('/api/admin/auth/login', {
    method: 'POST',
    body: JSON.stringify({ email: 'events.test@example.test', password: 'Changed-test-password-2026' }),
  });
  assert.equal(login.response.status, 200);
  accessToken = login.body.data.accessToken;
  await pool.query('UPDATE admin_users SET password_hash = $1 WHERE id = $2', [testPasswordHash, adminId]);
});

test('inactive administrator receives 403 and missing token receives 401', async () => {
  await pool.query('UPDATE admin_users SET is_active = false WHERE id = $1', [adminId]);

  const forbidden = await request('/api/admin/events', {
    method: 'POST',
    headers: { authorization: `Bearer ${accessToken}` },
    body: JSON.stringify({ title: 'Inactive', description: 'Test', location: 'Campus', category: 'GENERAL', startsAt: '2027-01-01T08:00:00Z', endsAt: '2027-01-01T10:00:00Z' }),
  });
  assert.equal(forbidden.response.status, 403);

  await pool.query('UPDATE admin_users SET is_active = true WHERE id = $1', [adminId]);
});
