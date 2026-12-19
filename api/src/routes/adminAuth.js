const crypto = require('crypto');
const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const prisma = require('../database/client');
const requireAdmin = require('../middleware/requireAdmin');

const router = express.Router();

const INVITATION_TTL_MS = 7 * 24 * 60 * 60 * 1000;
const EMAIL_PATTERN = /^[^@\s]+@[^@\s]+\.[^@\s]+$/;

function hashToken(token) {
  return crypto.createHash('sha256').update(token).digest('hex');
}

function httpError(status, message) {
  const error = new Error(message);
  error.httpStatus = status;
  return error;
}

function handleRouteError(error, res, next) {
  if (error.httpStatus) return res.status(error.httpStatus).json({ success: false, message: error.message });
  return next(error);
}

function signAccessToken(admin) {
  return jwt.sign(
    { sub: admin.id, email: admin.email, role: 'ADMIN', type: 'access' },
    process.env.JWT_ACCESS_SECRET,
    { expiresIn: process.env.JWT_ACCESS_TTL || '15m' },
  );
}

router.get('/me', requireAdmin, async (req, res, next) => {
  try {
    const admin = await prisma.adminUser.findUnique({
      where: { id: req.admin.id },
      select: { id: true, name: true, email: true, isActive: true, lastLoginAt: true },
    });

    if (!admin) return res.status(404).json({ success: false, message: 'Administrator not found.' });
    return res.json({ success: true, data: admin });
  } catch (error) {
    return next(error);
  }
});

router.patch('/profile', requireAdmin, async (req, res, next) => {
  try {
    const current = await prisma.adminUser.findUnique({ where: { id: req.admin.id } });
    if (!current) return res.status(404).json({ success: false, message: 'Administrator not found.' });

    const name = req.body.name === undefined ? current.name : String(req.body.name).trim();
    const email = req.body.email === undefined ? current.email : String(req.body.email).trim().toLowerCase();
    if (!name || !email) {
      return res.status(400).json({ success: false, message: 'Name and email are required.' });
    }

    if (email !== current.email) {
      const existing = await prisma.adminUser.findUnique({ where: { email } });
      if (existing) return res.status(409).json({ success: false, message: 'That email is already in use.' });
    }

    const data = { name, email };
    if (req.body.newPassword) {
      const currentPassword = String(req.body.currentPassword || '');
      const newPassword = String(req.body.newPassword);
      if (!currentPassword || !(await bcrypt.compare(currentPassword, current.passwordHash))) {
        return res.status(400).json({ success: false, message: 'Current password is incorrect.' });
      }
      if (newPassword.length < 12) {
        return res.status(400).json({ success: false, message: 'New password must be at least 12 characters.' });
      }
      data.passwordHash = await bcrypt.hash(newPassword, 12);
    }

    const admin = await prisma.adminUser.update({
      where: { id: current.id },
      data,
      select: { id: true, name: true, email: true, isActive: true, lastLoginAt: true },
    });
    return res.json({ success: true, data: admin });
  } catch (error) {
    return next(error);
  }
});

router.post('/login', async (req, res, next) => {
  try {
    const email = String(req.body.email || '').trim().toLowerCase();
    const password = String(req.body.password || '');

    if (!email || !password) {
      return res.status(400).json({ success: false, message: 'Email and password are required.' });
    }

    if (!process.env.JWT_ACCESS_SECRET) {
      return res.status(500).json({ success: false, message: 'Server authentication configuration is missing.' });
    }

    const admin = await prisma.adminUser.findUnique({ where: { email } });

    if (!admin || !admin.isActive) {
      return res.status(401).json({ success: false, message: 'Invalid credentials.' });
    }

    const passwordMatches = await bcrypt.compare(password, admin.passwordHash);

    if (!passwordMatches) {
      return res.status(401).json({ success: false, message: 'Invalid credentials.' });
    }

    await prisma.adminUser.update({
      where: { id: admin.id },
      data: { lastLoginAt: new Date() },
    });

    const accessToken = signAccessToken(admin);

    return res.json({
      success: true,
      data: {
        accessToken,
        admin: {
          id: admin.id,
          name: admin.name,
          email: admin.email,
          role: 'ADMIN',
        },
      },
    });
  } catch (error) {
    return next(error);
  }
});

router.post('/access-requests', async (req, res, next) => {
  try {
    const body = req.body || {};
    const name = String(body.name || '').trim();
    const email = String(body.email || '').trim().toLowerCase();
    const reason = String(body.reason || '').trim() || 'Requesting administrator access.';

    if (!name || !email) {
      return res.status(400).json({ success: false, message: 'Full name and email are required.' });
    }
    if (!EMAIL_PATTERN.test(email)) {
      return res.status(400).json({ success: false, message: 'Enter a valid email address.' });
    }

    const existingAdmin = await prisma.adminUser.findUnique({ where: { email } });
    if (existingAdmin) {
      return res.status(409).json({ success: false, message: 'An administrator with that email already exists.' });
    }

    const pendingRequest = await prisma.adminAccessRequest.findFirst({ where: { email, status: 'PENDING' } });
    if (pendingRequest) {
      return res.status(409).json({ success: false, message: 'An access request for that email is already pending review.' });
    }

    const accessRequest = await prisma.adminAccessRequest.create({
      data: { name, email, reason },
      select: { id: true, status: true, requestedAt: true },
    });

    return res.status(201).json({ success: true, data: accessRequest });
  } catch (error) {
    return next(error);
  }
});

router.get('/access-requests', requireAdmin, async (req, res, next) => {
  try {
    const status = String(req.query.status || '').trim().toUpperCase();
    const where = ['PENDING', 'APPROVED', 'REJECTED'].includes(status) ? { status } : {};

    const requests = await prisma.adminAccessRequest.findMany({
      where,
      orderBy: { requestedAt: 'desc' },
      include: {
        reviewedBy: { select: { id: true, name: true, email: true } },
        invitation: { select: { id: true, expiresAt: true, acceptedAt: true, revokedAt: true } },
      },
    });

    return res.json({ success: true, data: requests });
  } catch (error) {
    return next(error);
  }
});

router.post('/access-requests/:id/approve', requireAdmin, async (req, res, next) => {
  const invitationToken = crypto.randomBytes(32).toString('hex');
  const expiresAt = new Date(Date.now() + INVITATION_TTL_MS);

  try {
    const invitation = await prisma.$transaction(async (tx) => {
      const accessRequest = await tx.adminAccessRequest.findUnique({ where: { id: req.params.id } });
      if (!accessRequest) throw httpError(404, 'Access request not found.');
      if (accessRequest.status !== 'PENDING') throw httpError(409, 'Only pending requests can be approved.');

      const existingAdmin = await tx.adminUser.findUnique({ where: { email: accessRequest.email } });
      if (existingAdmin) throw httpError(409, 'An administrator with that email already exists.');

      await tx.adminAccessRequest.update({
        where: { id: accessRequest.id },
        data: { status: 'APPROVED', reviewedAt: new Date(), reviewedById: req.admin.id },
      });

      return tx.adminInvitation.create({
        data: {
          accessRequestId: accessRequest.id,
          createdById: req.admin.id,
          tokenHash: hashToken(invitationToken),
          expiresAt,
        },
      });
    });

    return res.status(201).json({
      success: true,
      data: { id: invitation.id, expiresAt: invitation.expiresAt, invitationToken },
    });
  } catch (error) {
    return handleRouteError(error, res, next);
  }
});

router.post('/access-requests/:id/reject', requireAdmin, async (req, res, next) => {
  try {
    const accessRequest = await prisma.adminAccessRequest.findUnique({ where: { id: req.params.id } });
    if (!accessRequest) return res.status(404).json({ success: false, message: 'Access request not found.' });
    if (accessRequest.status !== 'PENDING') {
      return res.status(409).json({ success: false, message: 'Only pending requests can be rejected.' });
    }

    const updated = await prisma.adminAccessRequest.update({
      where: { id: accessRequest.id },
      data: {
        status: 'REJECTED',
        reviewedAt: new Date(),
        reviewedById: req.admin.id,
        reviewNotes: String((req.body || {}).reviewNotes || '').trim() || null,
      },
      select: { id: true, status: true, reviewedAt: true },
    });

    return res.json({ success: true, data: updated });
  } catch (error) {
    return next(error);
  }
});

router.post('/invitations/accept', async (req, res, next) => {
  try {
    const body = req.body || {};
    const token = String(body.token || '').trim();
    const name = String(body.name || '').trim();
    const password = String(body.password || '');

    if (!token) {
      return res.status(400).json({ success: false, message: 'Invitation token is required.' });
    }
    if (password.length < 8 || !/\d/.test(password)) {
      return res.status(400).json({ success: false, message: 'Password must be at least 8 characters and include a number.' });
    }
    if (!process.env.JWT_ACCESS_SECRET) {
      return res.status(500).json({ success: false, message: 'Server authentication configuration is missing.' });
    }

    const invitation = await prisma.adminInvitation.findUnique({
      where: { tokenHash: hashToken(token) },
      include: { accessRequest: true },
    });

    if (!invitation || invitation.acceptedAt || invitation.revokedAt || invitation.expiresAt < new Date()) {
      return res.status(400).json({ success: false, message: 'Invitation is invalid, expired, or already used.' });
    }

    const accessRequest = invitation.accessRequest;
    const passwordHash = await bcrypt.hash(password, 12);

    const admin = await prisma.$transaction(async (tx) => {
      const existingAdmin = await tx.adminUser.findUnique({ where: { email: accessRequest.email } });
      if (existingAdmin) throw httpError(409, 'An administrator with that email already exists.');

      const created = await tx.adminUser.create({
        data: {
          name: name || accessRequest.name,
          email: accessRequest.email,
          passwordHash,
        },
      });

      await tx.adminInvitation.update({
        where: { id: invitation.id },
        data: { acceptedAt: new Date(), acceptedAdminId: created.id },
      });

      return created;
    });

    return res.status(201).json({
      success: true,
      data: {
        accessToken: signAccessToken(admin),
        admin: { id: admin.id, name: admin.name, email: admin.email, role: 'ADMIN' },
      },
    });
  } catch (error) {
    return handleRouteError(error, res, next);
  }
});

module.exports = router;
