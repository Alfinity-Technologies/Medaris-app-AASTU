const test = require('node:test');
const assert = require('node:assert/strict');
const bcrypt = require('bcryptjs');
const { Pool } = require('pg');

process.env.JWT_ACCESS_SECRET = 'database-endpoint-test-secret';

const app = require('../src/app');

const pool = new Pool({
  connectionString: process.env.DATABASE_URL || 'postgresql://postgres:postgres@localhost:5433/medresa',
});

let server;
let baseUrl;
let adminId;
let accessToken;
let installationSecret;

async function request(path, options = {}) {
  const response = await fetch(`${baseUrl}${path}`, {
    ...options,
    headers: {
      'content-type': 'application/json',
      ...(options.headers || {}),
    },
  });

  const text = await response.text();
  const body = text ? JSON.parse(text) : null;

  return { response, body };
}

test.before(async () => {
  const passwordHash = await bcrypt.hash('Endpoint-test-password-2026', 12);
  const existing = await pool.query(
    'SELECT id FROM admin_users WHERE LOWER(email) = LOWER($1)',
    ['endpoint.admin@example.test'],
  );

  if (existing.rows.length) {
    adminId = existing.rows[0].id;
    await pool.query(
      `UPDATE admin_users
       SET name = 'Endpoint Admin', password_hash = $1, is_active = true
       WHERE id = $2`,
      [passwordHash, adminId],
    );
  } else {
    const inserted = await pool.query(
      `INSERT INTO admin_users (name, email, password_hash, is_active)
       VALUES ('Endpoint Admin', 'endpoint.admin@example.test', $1, true)
       RETURNING id`,
      [passwordHash],
    );
    adminId = inserted.rows[0].id;
  }

  server = app.listen(0);
  await new Promise((resolve) => server.once('listening', resolve));
  baseUrl = `http://127.0.0.1:${server.address().port}`;

  const login = await request('/api/admin/auth/login', {
    method: 'POST',
    body: JSON.stringify({
      email: 'endpoint.admin@example.test',
      password: 'Endpoint-test-password-2026',
    }),
  });

  assert.equal(login.response.status, 200);
  accessToken = login.body.data.accessToken;
});

test.after(async () => {
  if (server) {
    await new Promise((resolve) => server.close(resolve));
  }

  if (adminId) {
    await pool.query(
      `DELETE FROM notification_deliveries
       WHERE notification_id IN (SELECT id FROM notifications WHERE created_by_id = $1)`,
      [adminId],
    );
    await pool.query('DELETE FROM notifications WHERE created_by_id = $1', [adminId]);
    await pool.query(
      `DELETE FROM announcement_attachments
       WHERE announcement_id IN (
         SELECT id FROM announcements WHERE created_by_id = $1 OR updated_by_id = $1
       )`,
      [adminId],
    );
    await pool.query(
      'DELETE FROM announcements WHERE created_by_id = $1 OR updated_by_id = $1',
      [adminId],
    );
    await pool.query(
      'DELETE FROM device_installations WHERE installation_uuid = $1',
      ['00000000-0000-4000-8000-000000000001'],
    );
    await pool.query('UPDATE admin_users SET is_active = false WHERE id = $1', [adminId]);
  }

  await pool.end();
});

test('announcement create, attachment, update, publish, retrieve, and delete flow', async () => {
  const unauthorized = await request('/api/admin/announcements', {
    method: 'POST',
    body: JSON.stringify({ title: 'Unauthorized', body: 'Body', category: 'General' }),
  });
  assert.equal(unauthorized.response.status, 401);

  const created = await request('/api/admin/announcements', {
    method: 'POST',
    headers: { authorization: `Bearer ${accessToken}` },
    body: JSON.stringify({
      title: 'Campus Update',
      body: 'A published announcement body.',
      category: 'Campus',
      attachments: [{
        fileName: 'notice.pdf',
        mimeType: 'application/pdf',
        fileSizeBytes: 2048,
        storageKey: 'endpoint-tests/notice.pdf',
      }],
    }),
  });

  assert.equal(created.response.status, 201);
  const announcementId = created.body.data.id;
  assert.equal(created.body.data.attachments.length, 1);

  const updated = await request(`/api/admin/announcements/${announcementId}`, {
    method: 'PATCH',
    headers: { authorization: `Bearer ${accessToken}` },
    body: JSON.stringify({ title: 'Updated Campus Update', category: 'Campus' }),
  });
  assert.equal(updated.response.status, 200);
  assert.equal(updated.body.data.title, 'Updated Campus Update');

  const published = await request(`/api/admin/announcements/${announcementId}/publish`, {
    method: 'POST',
    headers: { authorization: `Bearer ${accessToken}` },
    body: '{}',
  });
  assert.equal(published.response.status, 200);
  assert.equal(published.body.data.publicationStatus, 'PUBLISHED');

  const publicList = await request('/api/announcements?page=1&limit=20&category=campus');
  assert.equal(publicList.response.status, 200);
  assert.equal(publicList.body.pagination.total >= 1, true);

  const publicSingle = await request(`/api/announcements/${announcementId}`);
  assert.equal(publicSingle.response.status, 200);
  assert.equal(publicSingle.body.data.attachments.length, 1);

  const latest = await request('/api/announcements/latest?limit=3');
  assert.equal(latest.response.status, 200);
  assert.equal(latest.body.data.some((item) => item.id === announcementId), true);

  const archived = await request(`/api/admin/announcements/${announcementId}`, {
    method: 'DELETE',
    headers: { authorization: `Bearer ${accessToken}` },
    body: '{}',
  });
  assert.equal(archived.response.status, 200);
  assert.equal(archived.body.data.publicationStatus, 'ARCHIVED');

  globalThis.__announcementId = announcementId;
});

test('anonymous installation notification read/unread flow', async () => {
  const announcementId = globalThis.__announcementId;

  const register = await request('/api/notifications/installations/register', {
    method: 'POST',
    body: JSON.stringify({
      installationUuid: '00000000-0000-4000-8000-000000000001',
      platform: 'ANDROID',
      pushToken: 'endpoint-test-token',
      languageCode: 'en',
    }),
  });
  assert.equal(register.response.status, 200);
  installationSecret = register.body.data.installationSecret;
  assert.match(installationSecret, /^[a-f0-9]{64}$/);

  const unauthorized = await request('/api/notifications?installationUuid=00000000-0000-4000-8000-000000000001');
  assert.equal(unauthorized.response.status, 401);

  const takeover = await request('/api/notifications/installations/register', {
    method: 'POST',
    body: JSON.stringify({
      installationUuid: '00000000-0000-4000-8000-000000000001',
      platform: 'IOS',
      pushToken: 'attacker-token',
    }),
  });
  assert.equal(takeover.response.status, 401);

  const list = await request('/api/notifications?installationUuid=00000000-0000-4000-8000-000000000001&page=1&limit=20', {
    headers: { authorization: `Bearer ${installationSecret}` },
  });
  assert.equal(list.response.status, 200);

  const notification = list.body.data.find((item) => item.notificationType === 'ANNOUNCEMENT');
  assert.equal(notification ? true : false, true);

  const unreadBefore = await request('/api/notifications/unread-count?installationUuid=00000000-0000-4000-8000-000000000001', {
    headers: { authorization: `Bearer ${installationSecret}` },
  });
  assert.equal(unreadBefore.response.status, 200);
  assert.equal(unreadBefore.body.data.unreadCount >= 1, true);

  const read = await request(`/api/notifications/${notification.id}/read`, {
    method: 'POST',
    headers: { authorization: `Bearer ${installationSecret}` },
    body: JSON.stringify({ installationUuid: '00000000-0000-4000-8000-000000000001' }),
  });
  assert.equal(read.response.status, 200);
  assert.equal(read.body.data.delivery.status, 'READ');

  const unread = await request(`/api/notifications/${notification.id}/unread`, {
    method: 'POST',
    headers: { authorization: `Bearer ${installationSecret}` },
    body: JSON.stringify({ installationUuid: '00000000-0000-4000-8000-000000000001' }),
  });
  assert.equal(unread.response.status, 200);
  assert.equal(unread.body.data.delivery.status !== 'READ', true);

  const readAll = await request('/api/notifications/read-all', {
    method: 'POST',
    headers: { authorization: `Bearer ${installationSecret}` },
    body: JSON.stringify({ installationUuid: '00000000-0000-4000-8000-000000000001' }),
  });
  assert.equal(readAll.response.status, 200);

  const single = await request(`/api/notifications/${notification.id}?installationUuid=00000000-0000-4000-8000-000000000001`, {
    headers: { authorization: `Bearer ${installationSecret}` },
  });
  assert.equal(single.response.status, 200);

  assert.ok(announcementId);
});

test('admin notification creation supports announcement sources', async () => {
  const created = await request('/api/admin/announcements', {
    method: 'POST',
    headers: { authorization: `Bearer ${accessToken}` },
    body: JSON.stringify({
      title: 'Notification Source',
      body: 'Source announcement body.',
      category: 'General',
    }),
  });
  assert.equal(created.response.status, 201);

  const published = await request(`/api/admin/announcements/${created.body.data.id}/publish`, {
    method: 'POST',
    headers: { authorization: `Bearer ${accessToken}` },
    body: '{}',
  });
  assert.equal(published.response.status, 200);

  const notification = await request('/api/admin/notifications', {
    method: 'POST',
    headers: { authorization: `Bearer ${accessToken}` },
    body: JSON.stringify({
      title: 'New campus announcement',
      body: 'A new announcement is available.',
      notificationType: 'ANNOUNCEMENT',
      sourceId: created.body.data.id,
    }),
  });

  assert.equal(notification.response.status, 201);
  assert.equal(notification.body.data.notificationType, 'ANNOUNCEMENT');
});
