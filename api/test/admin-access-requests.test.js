const test = require('node:test');
const assert = require('node:assert/strict');
const bcrypt = require('bcryptjs');
const { Pool } = require('pg');

process.env.JWT_ACCESS_SECRET = 'access-requests-test-secret';

const app = require('../src/app');

const pool = new Pool({
  connectionString: process.env.DATABASE_URL || 'postgresql://postgres:postgres@localhost:5433/medresa',
});

const approverEmail = 'access.approver@example.test';
const applicantEmail = 'access.applicant@example.test';
const approverPassword = 'Access-approver-password-2026';
const applicantPassword = 'Applicant-password-2026';

let server;
let baseUrl;
let approverToken;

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

async function cleanup() {
  await pool.query(
    'DELETE FROM admin_invitations WHERE access_request_id IN (SELECT id FROM admin_access_requests WHERE email = $1)',
    [applicantEmail],
  );
  await pool.query('DELETE FROM admin_users WHERE email = $1', [applicantEmail]);
  await pool.query('DELETE FROM admin_access_requests WHERE email = $1', [applicantEmail]);
}

test.before(async () => {
  await cleanup();

  const passwordHash = await bcrypt.hash(approverPassword, 12);
  const existing = await pool.query('SELECT id FROM admin_users WHERE email = $1', [approverEmail]);
  if (existing.rows.length) {
    await pool.query('UPDATE admin_users SET password_hash = $1, is_active = true WHERE id = $2', [passwordHash, existing.rows[0].id]);
  } else {
    await pool.query(
      `INSERT INTO admin_users (name, email, password_hash, is_active)
       VALUES ('Access Approver', $1, $2, true)`,
      [approverEmail, passwordHash],
    );
  }

  server = app.listen(0);
  await new Promise((resolve) => server.once('listening', resolve));
  baseUrl = `http://127.0.0.1:${server.address().port}`;

  const login = await request('/api/admin/auth/login', {
    method: 'POST',
    body: JSON.stringify({ email: approverEmail, password: approverPassword }),
  });
  assert.equal(login.response.status, 200);
  approverToken = login.body.data.accessToken;
});

test.after(async () => {
  await cleanup();
  if (server) await new Promise((resolve) => server.close(resolve));
  await pool.end();
});

test('access request can be approved and the invitation accepted once', async () => {
  const submitted = await request('/api/admin/auth/access-requests', {
    method: 'POST',
    body: JSON.stringify({ name: 'Access Applicant', email: applicantEmail, reason: 'Need to manage content.' }),
  });
  assert.equal(submitted.response.status, 201);
  assert.equal(submitted.body.data.status, 'PENDING');

  const duplicate = await request('/api/admin/auth/access-requests', {
    method: 'POST',
    body: JSON.stringify({ name: 'Access Applicant', email: applicantEmail }),
  });
  assert.equal(duplicate.response.status, 409);

  const list = await request('/api/admin/auth/access-requests?status=PENDING', {
    headers: { authorization: `Bearer ${approverToken}` },
  });
  assert.equal(list.response.status, 200);
  const accessRequest = list.body.data.find((item) => item.email === applicantEmail);
  assert.ok(accessRequest);

  const approved = await request(`/api/admin/auth/access-requests/${accessRequest.id}/approve`, {
    method: 'POST',
    headers: { authorization: `Bearer ${approverToken}` },
    body: JSON.stringify({}),
  });
  assert.equal(approved.response.status, 201);
  assert.ok(approved.body.data.invitationToken);

  const accepted = await request('/api/admin/auth/invitations/accept', {
    method: 'POST',
    body: JSON.stringify({
      token: approved.body.data.invitationToken,
      name: 'Access Applicant',
      password: applicantPassword,
    }),
  });
  assert.equal(accepted.response.status, 201);
  assert.equal(accepted.body.data.admin.email, applicantEmail);
  assert.ok(accepted.body.data.accessToken);

  const reused = await request('/api/admin/auth/invitations/accept', {
    method: 'POST',
    body: JSON.stringify({ token: approved.body.data.invitationToken, password: applicantPassword }),
  });
  assert.equal(reused.response.status, 400);
});
