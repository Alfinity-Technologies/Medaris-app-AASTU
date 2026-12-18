const test = require('node:test');
const assert = require('node:assert/strict');
const r2 = require('../src/services/r2Storage');

const configKeys = [
  'R2_ACCOUNT_ID',
  'R2_ACCESS_KEY_ID',
  'R2_SECRET_ACCESS_KEY',
  'R2_BUCKET_NAME',
];

const previousConfig = Object.fromEntries(
  [...configKeys, 'R2_SIGNED_URL_TTL_SECONDS'].map((key) => [key, process.env[key]]),
);

test.after(() => {
  for (const [key, value] of Object.entries(previousConfig)) {
    if (value === undefined) delete process.env[key];
    else process.env[key] = value;
  }
});

test('R2 is configured only when every required setting is non-empty', () => {
  for (const key of configKeys) delete process.env[key];
  assert.equal(r2.isConfigured(), false);

  for (const key of configKeys) process.env[key] = `test-${key.toLowerCase()}`;
  assert.equal(r2.isConfigured(), true);

  process.env.R2_SECRET_ACCESS_KEY = '  ';
  assert.equal(r2.isConfigured(), false);
});

test('signed URL expiry accepts valid S3 limits and rejects invalid values', () => {
  delete process.env.R2_SIGNED_URL_TTL_SECONDS;
  assert.equal(r2.signedUrlTtl(), 900);
  assert.equal(r2.signedUrlTtl(1), 1);
  assert.equal(r2.signedUrlTtl(604800), 604800);
  assert.throws(() => r2.signedUrlTtl(0), /between 1 and 604800/);
  assert.throws(() => r2.signedUrlTtl(604801), /between 1 and 604800/);
  assert.throws(() => r2.signedUrlTtl('not-a-number'), /between 1 and 604800/);

  process.env.R2_SIGNED_URL_TTL_SECONDS = 'invalid';
  assert.throws(() => r2.signedUrlTtl(), /between 1 and 604800/);
});

test('storage keys sanitize filenames and keep generated names unique', () => {
  const first = r2.storageKey('qirat/pdf', 'kitab-id', '../unsafe name.pdf');
  const second = r2.storageKey('qirat/pdf', 'kitab-id', '../unsafe name.pdf');

  assert.match(first, /^qirat\/pdf\/kitab-id\/\d{4}-\d{2}-\d{2}\/[0-9a-f-]+-unsafe-name\.pdf$/);
  assert.notEqual(first, second);
});
