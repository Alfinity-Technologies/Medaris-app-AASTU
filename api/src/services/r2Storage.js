const crypto = require('crypto');
const fs = require('fs/promises');
const path = require('path');

const {
  S3Client,
  PutObjectCommand,
  DeleteObjectCommand,
  GetObjectCommand,
  HeadObjectCommand,
} = require('@aws-sdk/client-s3');
const { getSignedUrl } = require('@aws-sdk/s3-request-presigner');

function isConfigured() {
  return Boolean(
    process.env.R2_ACCOUNT_ID
    && process.env.R2_ACCESS_KEY_ID
    && process.env.R2_SECRET_ACCESS_KEY
    && process.env.R2_BUCKET_NAME
  );
}

function client() {
  if (!isConfigured()) {
    throw new Error('Cloudflare R2 storage is not configured.');
  }

  return new S3Client({
    region: 'auto',
    endpoint: `https://${process.env.R2_ACCOUNT_ID}.r2.cloudflarestorage.com`,
    credentials: {
      accessKeyId: process.env.R2_ACCESS_KEY_ID,
      secretAccessKey: process.env.R2_SECRET_ACCESS_KEY,
    },
  });
}

function bucket() {
  return process.env.R2_BUCKET_NAME;
}

function localStorageRoot() {
  return path.resolve(
    process.env.LOCAL_STORAGE_DIR || path.join(__dirname, '..', '..', 'storage'),
  );
}

function localPath(key) {
  const root = localStorageRoot();
  const target = path.resolve(root, key);
  if (target !== root && !target.startsWith(root + path.sep)) {
    throw new Error('Invalid storage key.');
  }
  return target;
}

function safeName(fileName) {
  return String(fileName || 'file')
    .normalize('NFKC')
    .replace(/[^a-zA-Z0-9._-]+/g, '-')
    .replace(/^-+|-+$/g, '')
    .slice(0, 180) || 'file';
}

function storageKey(type, recordId, fileName) {
  const now = new Date();
  const date = now.toISOString().slice(0, 10);
  return `${type}/${recordId}/${date}/${crypto.randomUUID()}-${safeName(fileName)}`;
}

async function putFile({ key, body, mimeType, contentLength }) {
  if (!isConfigured()) {
    const target = localPath(key);
    await fs.mkdir(path.dirname(target), { recursive: true });
    await fs.writeFile(target, body);
    return;
  }

  await client().send(new PutObjectCommand({
    Bucket: bucket(),
    Key: key,
    Body: body,
    ContentType: mimeType,
    ContentLength: contentLength,
  }));
}

async function deleteFile(key) {
  if (!isConfigured()) {
    await fs.rm(localPath(key), { force: true });
    return;
  }

  await client().send(new DeleteObjectCommand({
    Bucket: bucket(),
    Key: key,
  }));
}

async function headFile(key) {
  if (!isConfigured()) {
    await fs.access(localPath(key));
    return;
  }

  await client().send(new HeadObjectCommand({
    Bucket: bucket(),
    Key: key,
  }));
}

async function downloadUrl(key, expiresIn) {
  if (!isConfigured()) {
    throw new Error('Signed download URLs require Cloudflare R2.');
  }

  const ttl = Number(expiresIn || process.env.R2_SIGNED_URL_TTL_SECONDS || 900);
  return getSignedUrl(client(), new GetObjectCommand({
    Bucket: bucket(),
    Key: key,
  }), { expiresIn: ttl });
}

async function getObject(key) {
  if (!isConfigured()) {
    const body = await fs.readFile(localPath(key));
    return {
      body,
      mimeType: 'application/octet-stream',
      contentLength: body.length,
    };
  }

  const result = await client().send(new GetObjectCommand({
    Bucket: bucket(),
    Key: key,
  }));

  const chunks = [];
  for await (const chunk of result.Body) {
    chunks.push(Buffer.isBuffer(chunk) ? chunk : Buffer.from(chunk));
  }

  return {
    body: Buffer.concat(chunks),
    mimeType: result.ContentType || 'application/octet-stream',
    contentLength: result.ContentLength,
  };
}

module.exports = {
  isConfigured,
  storageKey,
  putFile,
  deleteFile,
  headFile,
  downloadUrl,
  getObject,
};
