const test = require('node:test');
const assert = require('node:assert/strict');
const bcrypt = require('bcryptjs');
const { Pool } = require('pg');

process.env.JWT_ACCESS_SECRET = 'qirat-material-test-secret';

const app = require('../src/app');

const pool = new Pool({
  connectionString: process.env.DATABASE_URL || 'postgresql://postgres:postgres@localhost:5433/medresa',
});

let server;
let baseUrl;
let adminId;
let accessToken;
let firstKitabId;
let scheduleId;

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
  const passwordHash = await bcrypt.hash('Qirat-test-password-2026', 12);
  const existing = await pool.query(
    'SELECT id FROM admin_users WHERE email = $1',
    ['qirat.test@example.test'],
  );

  if (existing.rows.length) {
    adminId = existing.rows[0].id;
    await pool.query(
      'UPDATE admin_users SET password_hash = $1, is_active = true WHERE id = $2',
      [passwordHash, adminId],
    );
  } else {
    const inserted = await pool.query(
      `INSERT INTO admin_users (name, email, password_hash, is_active)
       VALUES ('Qirat Test Admin', 'qirat.test@example.test', $1, true) RETURNING id`,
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
      email: 'qirat.test@example.test',
      password: 'Qirat-test-password-2026',
    }),
  });

  assert.equal(login.response.status, 200);
  accessToken = login.body.data.accessToken;
});

test.after(async () => {
  if (scheduleId) {
    await pool.query('DELETE FROM qirat_schedules WHERE id = $1', [scheduleId]).catch(() => {});
  }
  if (firstKitabId) {
    await pool.query('DELETE FROM notifications WHERE kitab_id = $1', [firstKitabId]).catch(() => {});
    await pool.query('DELETE FROM kitabs WHERE id = $1', [firstKitabId]).catch(() => {});
  }
  if (adminId) {
    await pool.query('UPDATE admin_users SET is_active = false WHERE id = $1', [adminId]);
  }
  if (server) await new Promise((resolve) => server.close(resolve));
  await pool.end();
});

test('kitab create, update, current, previous, public retrieve flow', async () => {
  const unauthorized = await request('/api/admin/kitabs', {
    method: 'POST',
    body: JSON.stringify({ title: 'Unauthorized Kitab' }),
  });
  assert.equal(unauthorized.response.status, 401);

  const created = await request('/api/admin/kitabs', {
    method: 'POST',
    headers: { authorization: `Bearer ${accessToken}` },
    body: JSON.stringify({
      title: 'Tuhfat al-Atfal',
      description: 'An introductory tajwid text.',
      category: 'Qirat',
      authorName: 'Al-Jamzuri',
      isCurrent: true,
      publicationStatus: 'PUBLISHED',
    }),
  });

  assert.equal(created.response.status, 201);
  firstKitabId = created.body.data.id;
  assert.equal(created.body.data.category, 'Qirat');
  assert.equal(created.body.data.isCurrent, true);

  const updated = await request(`/api/admin/kitabs/${firstKitabId}`, {
    method: 'PATCH',
    headers: { authorization: `Bearer ${accessToken}` },
    body: JSON.stringify({ title: 'Tuhfat al-Atfal Updated', category: 'Tajwid' }),
  });
  assert.equal(updated.response.status, 200);
  assert.equal(updated.body.data.title, 'Tuhfat al-Atfal Updated');

  const current = await request('/api/kitabs/current');
  assert.equal(current.response.status, 200);
  assert.equal(current.body.data.id, firstKitabId);

  const publicKitab = await request(`/api/kitabs/${firstKitabId}`);
  assert.equal(publicKitab.response.status, 200);

  const previous = await request('/api/kitabs/previous');
  assert.equal(previous.response.status, 200);
});

test('qirat schedule create, update, retrieve, date, weekly, delete flow', async () => {
  const lessonDate = '2026-12-10';

  const invalid = await request('/api/admin/qirat-schedules', {
    method: 'POST',
    headers: { authorization: `Bearer ${accessToken}` },
    body: JSON.stringify({
      lessonDate,
      startTime: '09:00',
      endTime: '08:00',
      location: 'Room B-201',
    }),
  });
  assert.equal(invalid.response.status, 400);

  const created = await request('/api/admin/qirat-schedules', {
    method: 'POST',
    headers: { authorization: `Bearer ${accessToken}` },
    body: JSON.stringify({
      lessonDate,
      startTime: '08:00',
      endTime: '09:30',
      location: 'Room B-201',
      lessonTitle: 'Tajwid practice',
      kitabId: firstKitabId,
      status: 'SCHEDULED',
    }),
  });

  assert.equal(created.response.status, 201);
  scheduleId = created.body.data.id;

  const updated = await request(`/api/admin/qirat-schedules/${scheduleId}`, {
    method: 'PATCH',
    headers: { authorization: `Bearer ${accessToken}` },
    body: JSON.stringify({
      startTime: '09:00',
      endTime: '10:30',
      location: 'Room C-101',
    }),
  });
  assert.equal(updated.response.status, 200);
  assert.equal(updated.body.data.location, 'Room C-101');

  const byDate = await request(`/api/qirat-schedules/date/${lessonDate}`);
  assert.equal(byDate.response.status, 200);
  assert.equal(byDate.body.data.some((item) => item.id === scheduleId), true);

  const weekly = await request('/api/qirat-schedules/weekly?start=2026-12-07');
  assert.equal(weekly.response.status, 200);

  const single = await request(`/api/qirat-schedules/${scheduleId}`);
  assert.equal(single.response.status, 200);

  const deleted = await request(`/api/admin/qirat-schedules/${scheduleId}`, {
    method: 'DELETE',
    headers: { authorization: `Bearer ${accessToken}` },
  });
  assert.equal(deleted.response.status, 200);
  scheduleId = null;
});

test('material file upload returns configuration or validation error without secrets', async () => {
  const noFile = await request(`/api/admin/material-files/${firstKitabId}/PDF`, {
    method: 'POST',
    headers: { authorization: `Bearer ${accessToken}` },
  });

  assert.equal(noFile.response.status >= 400, true);
  assert.equal(noFile.body.success, false);
});
