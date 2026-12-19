const test = require('node:test');
const assert = require('node:assert/strict');
require('dotenv').config();
const { Pool } = require('pg');

const pool = new Pool({
  connectionString: process.env.DATABASE_URL || 'postgresql://postgres:postgres@localhost:5433/medresa',
});

let activeClient = null;
let savepointSequence = 0;

async function withRollback(callback) {
  const client = await pool.connect();
  try {
    await client.query('BEGIN');
    activeClient = client;
    await callback(client);
  } finally {
    activeClient = null;
    await client.query('ROLLBACK').catch(() => {});
    client.release();
  }
}

async function expectViolation(callback, constraintOrMessage) {
  if (!activeClient) {
    throw new Error('expectViolation must run inside withRollback');
  }

  const savepoint = `test_savepoint_${++savepointSequence}`;
  await activeClient.query(`SAVEPOINT ${savepoint}`);

  await assert.rejects(callback, (error) => {
    assert.equal(error.severity, 'ERROR');
    if (constraintOrMessage) {
      assert.match(`${error.constraint || ''} ${error.message}`, new RegExp(constraintOrMessage, 'i'));
    }
    return true;
  });

  await activeClient.query(`ROLLBACK TO SAVEPOINT ${savepoint}`);
}

test('case-insensitive administrator emails are unique', async () => {
  await withRollback(async (client) => {
    await client.query(
      'INSERT INTO admin_users (name, email, password_hash) VALUES ($1, $2, $3)',
      ['Email Test', 'Case.Test@example.test', '$2a$12$test'],
    );

    await expectViolation(
      () => client.query(
        'INSERT INTO admin_users (name, email, password_hash) VALUES ($1, $2, $3)',
        ['Email Test 2', 'case.test@EXAMPLE.test', '$2a$12$test'],
      ),
      'email_lower',
    );
  });
});

test('only one published current kitab is allowed', async () => {
  await withRollback(async (client) => {
    const admin = await client.query(
      'INSERT INTO admin_users (name, email, password_hash) VALUES ($1, $2, $3) RETURNING id',
      ['Kitab Test', 'kitab.test@example.test', '$2a$12$test'],
    );

    await client.query(
      `INSERT INTO kitabs (title, uploading_admin_id, is_current, publication_status)
       VALUES ($1, $2, true, 'PUBLISHED')`,
      ['Current Kitab', admin.rows[0].id],
    );

    await expectViolation(
      () => client.query(
        `INSERT INTO kitabs (title, uploading_admin_id, is_current, publication_status)
         VALUES ($1, $2, true, 'PUBLISHED')`,
        ['Second Current Kitab', admin.rows[0].id],
      ),
      'kitabs_one_current',
    );
  });
});

test('kitab supports many audio files and at most one PDF', async () => {
  await withRollback(async (client) => {
    const admin = await client.query(
      'INSERT INTO admin_users (name, email, password_hash) VALUES ($1, $2, $3) RETURNING id',
      ['File Test', 'file.test@example.test', '$2a$12$test'],
    );
    const kitab = await client.query(
      `INSERT INTO kitabs (title, uploading_admin_id, publication_status)
       VALUES ($1, $2, 'PUBLISHED') RETURNING id`,
      ['File Kitab', admin.rows[0].id],
    );

    await client.query(
      `INSERT INTO material_files
       (kitab_id, uploading_admin_id, file_name, file_role, mime_type, file_size_bytes, storage_key, publication_status)
       VALUES ($1, $2, 'kitab.pdf', 'PDF', 'application/pdf', 100, 'test/kitab.pdf', 'PUBLISHED')`,
      [kitab.rows[0].id, admin.rows[0].id],
    );

    await client.query(
      `INSERT INTO material_files
       (kitab_id, uploading_admin_id, file_name, file_role, mime_type, file_size_bytes, storage_key, duration_seconds, track_number, publication_status)
       VALUES ($1, $2, 'track-1.mp3', 'AUDIO', 'audio/mpeg', 200, 'test/track-1.mp3', 120, 1, 'PUBLISHED')`,
      [kitab.rows[0].id, admin.rows[0].id],
    );

    await client.query(
      `INSERT INTO material_files
       (kitab_id, uploading_admin_id, file_name, file_role, mime_type, file_size_bytes, storage_key, duration_seconds, track_number, publication_status)
       VALUES ($1, $2, 'track-2.mp3', 'AUDIO', 'audio/mpeg', 300, 'test/track-2.mp3', 180, 2, 'PUBLISHED')`,
      [kitab.rows[0].id, admin.rows[0].id],
    );

    await expectViolation(
      () => client.query(
        `INSERT INTO material_files
         (kitab_id, uploading_admin_id, file_name, file_role, mime_type, file_size_bytes, storage_key, publication_status)
         VALUES ($1, $2, 'second.pdf', 'PDF', 'application/pdf', 400, 'test/second.pdf', 'PUBLISHED')`,
        [kitab.rows[0].id, admin.rows[0].id],
      ),
      'one_pdf',
    );
  });
});

test('event and schedule end times must follow start times', async () => {
  await withRollback(async (client) => {
    const admin = await client.query(
      'INSERT INTO admin_users (name, email, password_hash) VALUES ($1, $2, $3) RETURNING id',
      ['Time Test', 'time.test@example.test', '$2a$12$test'],
    );

    await expectViolation(
      () => client.query(
        `INSERT INTO events (title, description, event_type, starts_at, ends_at, location, created_by_id)
         VALUES ('Invalid Event', 'Time test', 'GENERAL', '2026-12-01T10:00:00Z', '2026-12-01T09:00:00Z', 'Campus', $1)`,
        [admin.rows[0].id],
      ),
      'events_end_after_start',
    );

    await expectViolation(
      () => client.query(
        `INSERT INTO qirat_schedules (lesson_title, lesson_date, start_time, end_time, location)
         VALUES ('Invalid Lesson', '2026-12-01', '10:00:00', '09:00:00', 'Room')`,
      ),
      'qirat_schedules_end_after_start',
    );
  });
});

test('administrator deactivation preserves kitab history', async () => {
  await withRollback(async (client) => {
    const admin = await client.query(
      'INSERT INTO admin_users (name, email, password_hash) VALUES ($1, $2, $3) RETURNING id',
      ['Deactivation Test', 'deactivation.test@example.test', '$2a$12$test'],
    );

    const kitab = await client.query(
      `INSERT INTO kitabs (title, uploading_admin_id, publication_status)
       VALUES ('Historical Kitab', $1, 'ARCHIVED') RETURNING id`,
      [admin.rows[0].id],
    );

    await client.query('UPDATE admin_users SET is_active = false WHERE id = $1', [admin.rows[0].id]);

    const result = await client.query('SELECT id, title FROM kitabs WHERE id = $1', [kitab.rows[0].id]);
    assert.equal(result.rows.length, 1);
  });
});

test('invitation acceptance rejects reuse and expiry', async () => {
  await withRollback(async (client) => {
    const approver = await client.query(
      'INSERT INTO admin_users (name, email, password_hash) VALUES ($1, $2, $3) RETURNING id',
      ['Invitation Approver', 'invitation.approver@example.test', '$2a$12$test'],
    );

    const request = await client.query(
      `INSERT INTO admin_access_requests
       (name, email, reason, status, reviewed_at, reviewed_by_id)
       VALUES ('Applicant', 'applicant@example.test', 'Test access', 'APPROVED', NOW(), $1) RETURNING id`,
      [approver.rows[0].id],
    );

    const invitation = await client.query(
      `INSERT INTO admin_invitations
       (access_request_id, created_by_id, token_hash, expires_at)
       VALUES ($1, $2, 'test-token-hash', NOW() + interval '1 hour') RETURNING id`,
      [request.rows[0].id, approver.rows[0].id],
    );

    const applicant = await client.query(
      'INSERT INTO admin_users (name, email, password_hash) VALUES ($1, $2, $3) RETURNING id',
      ['Applicant', 'applicant@example.test', '$2a$12$test'],
    );

    await client.query(
      'UPDATE admin_invitations SET accepted_at = NOW(), accepted_admin_id = $1 WHERE id = $2',
      [applicant.rows[0].id, invitation.rows[0].id],
    );

    await expectViolation(
      () => client.query(
        'UPDATE admin_invitations SET accepted_at = NOW() + interval \'1 second\' WHERE id = $1',
        [invitation.rows[0].id],
      ),
      'already been accepted',
    );

    const expiredRequest = await client.query(
      `INSERT INTO admin_access_requests
       (name, email, reason, status, reviewed_at, reviewed_by_id)
       VALUES ('Expired Applicant', 'expired@example.test', 'Test access', 'APPROVED', NOW(), $1) RETURNING id`,
      [approver.rows[0].id],
    );

    const expiredInvitation = await client.query(
      `INSERT INTO admin_invitations
       (access_request_id, created_by_id, token_hash, expires_at)
       VALUES ($1, $2, 'expired-token-hash', NOW() + interval '1 hour') RETURNING id`,
      [expiredRequest.rows[0].id, approver.rows[0].id],
    );

    await client.query(
      'UPDATE admin_invitations SET expires_at = NOW() - interval \'1 minute\' WHERE id = $1',
      [expiredInvitation.rows[0].id],
    );

    await expectViolation(
      () => client.query(
        'UPDATE admin_invitations SET accepted_at = NOW(), accepted_admin_id = $1 WHERE id = $2',
        [applicant.rows[0].id, expiredInvitation.rows[0].id],
      ),
      'invitation has expired',
    );
  });
});

test('anonymous installations can track per-device notification reads', async () => {
  await withRollback(async (client) => {
    const admin = await client.query(
      'INSERT INTO admin_users (name, email, password_hash) VALUES ($1, $2, $3) RETURNING id',
      ['Notification Test', 'notification.test@example.test', '$2a$12$test'],
    );

    const kitab = await client.query(
      `INSERT INTO kitabs (title, uploading_admin_id, publication_status)
       VALUES ('Notification Kitab', $1, 'PUBLISHED') RETURNING id`,
      [admin.rows[0].id],
    );

    const notification = await client.query(
      `INSERT INTO notifications
       (title, body, notification_type, publication_status, published_at, kitab_id, created_by_id)
       VALUES ('Test Notification', 'Test body', 'KITAB', 'PUBLISHED', NOW(), $1, $2)
       RETURNING id`,
      [kitab.rows[0].id, admin.rows[0].id],
    );

    const device = await client.query(
      `INSERT INTO device_installations (installation_uuid, platform, language_code)
       VALUES (gen_random_uuid(), 'ANDROID', 'en') RETURNING id`,
    );

    const delivery = await client.query(
      `INSERT INTO notification_deliveries
       (notification_id, device_installation_id, delivery_status)
       VALUES ($1, $2, 'DELIVERED') RETURNING id`,
      [notification.rows[0].id, device.rows[0].id],
    );

    await client.query(
      `UPDATE notification_deliveries
       SET delivery_status = 'READ', read_at = NOW()
       WHERE id = $1`,
      [delivery.rows[0].id],
    );

    const readState = await client.query(
      'SELECT delivery_status, read_at FROM notification_deliveries WHERE id = $1',
      [delivery.rows[0].id],
    );

    assert.equal(readState.rows[0].delivery_status, 'READ');
    assert.ok(readState.rows[0].read_at);

    await expectViolation(
      () => client.query(
        `INSERT INTO notifications (title, body, notification_type, publication_status, published_at, created_by_id)
         VALUES ('Invalid Notification', 'Test body', 'KITAB', 'PUBLISHED', NOW(), $1)`,
        [admin.rows[0].id],
      ),
      'notifications_source_matches_type',
    );
  });
});

test('invalid foreign keys are rejected', async () => {
  await withRollback(async (client) => {
    await expectViolation(
      () => client.query(
        `INSERT INTO admin_access_requests (name, email, reason, status, reviewed_at, reviewed_by_id)
         VALUES ('Invalid', 'invalid@example.test', 'Test', 'APPROVED', NOW(), gen_random_uuid())`,
      ),
      'foreign key',
    );
  });
});

test.after(async () => {
  await pool.end();
});
