const crypto = require('crypto');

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
  await client().send(new PutObjectCommand({
    Bucket: bucket(),
    Key: key,
    Body: body,
    ContentType: mimeType,
    ContentLength: contentLength,
  }));
}

async function deleteFile(key) {
  await client().send(new DeleteObjectCommand({
    Bucket: bucket(),
    Key: key,
  }));
}

async function headFile(key) {
  await client().send(new HeadObjectCommand({
    Bucket: bucket(),
    Key: key,
  }));
}

async function downloadUrl(key, expiresIn) {
  const ttl = Number(expiresIn || process.env.R2_SIGNED_URL_TTL_SECONDS || 900);
  return getSignedUrl(client(), new GetObjectCommand({
    Bucket: bucket(),
    Key: key,
  }), { expiresIn: ttl });
}

async function getObject(key) {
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
