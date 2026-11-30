const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const prisma = require('../database/client');

const router = express.Router();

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
