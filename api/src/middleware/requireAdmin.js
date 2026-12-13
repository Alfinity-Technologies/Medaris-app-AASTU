const jwt = require('jsonwebtoken');
const prisma = require('../database/client');

const ADMIN_PERMISSIONS = new Set([
  'announcements.manage',
  'notifications.manage',
  'qirat.manage',
  'kitabs.manage',
  'files.manage',
  'events.manage',
  'users.manage',
]);

async function requireAdmin(req, res, next) {
  const authorization = req.get('authorization') || '';
  const [scheme, token] = authorization.split(' ');

  if (scheme !== 'Bearer' || !token) {
    return res.status(401).json({ success: false, message: 'Authentication required.' });
  }

  try {
    const payload = jwt.verify(token, process.env.JWT_ACCESS_SECRET);

    if (payload.type !== 'access' || payload.role !== 'ADMIN') {
      return res.status(403).json({ success: false, message: 'Administrator access required.' });
    }

    const admin = await prisma.adminUser.findUnique({ where: { id: payload.sub } });

    if (!admin || !admin.isActive) {
      return res.status(403).json({ success: false, message: 'Administrator account is inactive.' });
    }

    req.admin = {
      id: admin.id,
      email: admin.email,
      name: admin.name,
      role: 'ADMIN',
      permissions: [...ADMIN_PERMISSIONS],
    };

    return next();
  } catch {
    return res.status(401).json({ success: false, message: 'Invalid or expired access token.' });
  }
}

function requirePermission(permission) {
  return (req, res, next) => {
    if (!req.admin || !ADMIN_PERMISSIONS.has(permission)) {
      return res.status(403).json({ success: false, message: 'Required permission is missing.' });
    }

    return next();
  };
}

requireAdmin.requirePermission = requirePermission;

module.exports = requireAdmin;
