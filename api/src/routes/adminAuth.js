const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const prisma = require('../database/client');
const requireAdmin = require('../middleware/requireAdmin');

const router = express.Router();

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

    const accessToken = jwt.sign(
      { sub: admin.id, email: admin.email, role: 'ADMIN', type: 'access' },
      process.env.JWT_ACCESS_SECRET,
      { expiresIn: process.env.JWT_ACCESS_TTL || '15m' },
    );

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

module.exports = router;
