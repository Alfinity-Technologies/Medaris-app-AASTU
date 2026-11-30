const jwt = require('jsonwebtoken');

function requireAdmin(req, res, next) {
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

    req.admin = {
      id: payload.sub,
      email: payload.email,
      role: 'ADMIN',
    };

    return next();
  } catch {
    return res.status(401).json({ success: false, message: 'Invalid or expired access token.' });
  }
}

module.exports = requireAdmin;
