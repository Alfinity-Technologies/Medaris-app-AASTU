const crypto = require('node:crypto');
const prisma = require('../database/client');

function createInstallationSecret() {
  return crypto.randomBytes(32).toString('hex');
}

function hashInstallationSecret(secret) {
  return crypto.createHash('sha256').update(secret).digest('hex');
}

function hasInstallationSecret(installation, req) {
  const authorization = req.get('authorization') || '';
  const match = authorization.match(/^Bearer\s+([^\s]+)$/i);

  if (!installation?.authTokenHash || !match || !/^[a-f0-9]{64}$/i.test(installation.authTokenHash)) {
    return false;
  }

  const expected = Buffer.from(installation.authTokenHash, 'hex');
  const actual = Buffer.from(hashInstallationSecret(match[1]), 'hex');
  return crypto.timingSafeEqual(expected, actual);
}

async function findAuthorizedInstallation(req) {
  const installationUuid = String(req.query.installationUuid || req.body?.installationUuid || '').trim();

  if (!installationUuid) {
    return { error: 'installationUuid is required.', status: 400 };
  }

  const installation = await prisma.deviceInstallation.findUnique({
    where: { installationUuid },
  });

  if (!hasInstallationSecret(installation, req)) {
    return { error: 'Invalid installation credentials.', status: 401 };
  }

  return { installation };
}

module.exports = {
  createInstallationSecret,
  findAuthorizedInstallation,
  hashInstallationSecret,
  hasInstallationSecret,
};
