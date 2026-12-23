const crypto = require('crypto');
const fs = require('fs/promises');
const path = require('path');

const {
  S3Client,
  PutObjectCommand,
  DeleteObjectCommand,
  GetObjectCommand,
  HeadObjectCommand,
  HeadBucketCommand,
} = require('@aws-sdk/client-s3');
const { getSignedUrl } = require('@aws-sdk/s3-request-presigner');

let cachedClient;
let cachedClientConfig;

function configuration() {
  return {
    accountId: String(process.env.R2_ACCOUNT_ID || '').trim(),
    accessKeyId: String(process.env.R2_ACCESS_KEY_ID || '').trim(),
    secretAccessKey: String(process.env.R2_SECRET_ACCESS_KEY || '').trim(),
    bucketName: String(process.env.R2_BUCKET_NAME || '').trim(),
  };
}

function isConfigured() {
  return Object.values(configuration()).every(Boolean);
}

function client() {
  const config = configuration();
  if (!Object.values(config).every(Boolean)) {
    const error = new Error('Cloudflare R2 storage is not configured.');
    error.code = 'R2_NOT_CONFIGURED';
    throw error;
  }

  const clientConfig = JSON.stringify(config);
  if (!cachedClient || cachedClientConfig !== clientConfig) {
    cachedClient?.destroy();
    cachedClient = new S3Client({
      region: 'auto',
      endpoint: `https://${config.accountId}.r2.cloudflarestorage.com`,
      credentials: {
        accessKeyId: config.accessKeyId,
        secretAccessKey: config.secretAccessKey,
      },
    });
    cachedClientConfig = clientConfig;
  }

  return cachedClient;
}

function bucket() {
  return configuration().bucketName;
}

function signedUrlTtl(expiresIn) {
  const configuredTtl = process.env.R2_SIGNED_URL_TTL_SECONDS;
  const ttl = Number(expiresIn ?? (configuredTtl ? configuredTtl : 900));
  if (!Number.isInteger(ttl) || ttl < 1 || ttl > 604800) {
    throw new Error('R2 signed URL expiry must be an integer between 1 and 604800 seconds.');
  }
  return ttl;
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
    .replace(/^\.+/, '')
    .replace(/^-+|-+$/g, '')
    .slice(0, 180) || 'file';
}

function storageKey(type, recordId, fileName) {
  const now = new Date();
  const date = now.toISOString().slice(0, 10);
  return `${type}/${recordId}/${date}/${crypto.randomUUID()}-${safeName(fileName)}`;
}

async function checkConnection() {
  await client().send(new HeadBucketCommand({ Bucket: bucket() }));
  return true;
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

  return getSignedUrl(client(), new GetObjectCommand({
    Bucket: bucket(),
    Key: key,
  }), { expiresIn: signedUrlTtl(expiresIn) });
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

  if (!result.Body) {
    throw new Error('Cloudflare R2 returned an empty object body.');
  }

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
  checkConnection,
  signedUrlTtl,
  storageKey,
  putFile,
  deleteFile,
  headFile,
  downloadUrl,
  getObject,
};
