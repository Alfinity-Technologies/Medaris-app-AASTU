
const express = require('express');
const path = require('node:path');
require('dotenv').config({ path: path.resolve(__dirname, '../.env') });

const prisma = require('./database/client');
const requireAdmin = require('./middleware/requireAdmin');
const adminAuthRouter = require('./routes/adminAuth');
const announcementRouter = require('./routes/announcements');
const notificationRouter = require('./routes/notifications');
const adminNotificationRouter = require('./routes/adminNotifications');
const qiratScheduleRouter = require('./routes/qiratSchedules');
const kitabRouter = require('./routes/kitabs');
const materialFileRouter = require('./routes/materialFiles');
const eventRouter = require('./routes/events');
const deviceProfileRouter = require('./routes/deviceProfiles');
const dashboardRouter = require('./routes/dashboard');
const r2 = require('./services/r2Storage');

const app = express();

// Render terminates TLS at its proxy. Trust the proxy so fallback download
// URLs use https instead of an unreachable http URL on Android.
app.set('trust proxy', 1);

app.use((req, res, next) => {
  res.header('Access-Control-Allow-Origin', '*');
  res.header('Access-Control-Allow-Methods', 'GET,POST,PUT,PATCH,DELETE,OPTIONS');
  res.header('Access-Control-Allow-Headers', 'Content-Type, Authorization');
  if (req.method === 'OPTIONS') {
    return res.sendStatus(204);
  }
  return next();
});

app.use(express.json({ limit: '2mb' }));

const apiHealthResponse = (req, res) => {
  res.status(200).json({
    success: true,
    message: 'Medaris API is running!',
  });
};

app.get('/', apiHealthResponse);
app.get('/health', apiHealthResponse);
app.get('/api/health', apiHealthResponse);

app.get('/health/db', async (req, res) => {
  try {
    await prisma.$queryRaw`SELECT 1`;
    return res.json({ success: true, data: { connected: true } });
  } catch (error) {
    console.error('Database connectivity check failed.', {
      name: error.name,
      code: error.code,
    });
    return res.status(503).json({
      success: false,
      data: { connected: false },
      message: 'Database is unavailable.',
    });
  }
});

app.get('/api/health/storage', async (req, res) => {
  if (!r2.isConfigured()) {
    return res.status(503).json({
      success: false,
      data: { configured: false, connected: false },
      message: 'Cloudflare R2 storage is not configured.',
    });
  }

  try {
    await r2.checkConnection();
    return res.json({
      success: true,
      data: { configured: true, connected: true },
    });
  } catch (error) {
    console.error('Cloudflare R2 connectivity check failed.', {
      name: error.name,
      code: error.Code || error.code,
    });
    return res.status(503).json({
      success: false,
      data: { configured: true, connected: false },
      message: 'Cloudflare R2 is configured but could not be reached.',
    });
  }
});

app.use('/api/admin/auth', adminAuthRouter);

app.get('/api/admin/announcements', requireAdmin, async (req, res, next) => {
  try {
    const page = Math.max(Number(req.query.page) || 1, 1);
    const limit = Math.min(Math.max(Number(req.query.limit) || 20, 1), 100);
    const category = String(req.query.category || '').trim();
    const status = String(req.query.status || '').trim().toUpperCase();

    const where = {};
    if (category) where.category = { contains: category, mode: 'insensitive' };
    if (['DRAFT', 'PUBLISHED', 'ARCHIVED'].includes(status)) {
      where.publicationStatus = status;
    }

    const [announcements, total] = await Promise.all([
      prisma.announcement.findMany({
        where,
        include: { attachments: true, createdBy: true },
        orderBy: { updatedAt: 'desc' },
        skip: (page - 1) * limit,
        take: limit,
      }),
      prisma.announcement.count({ where }),
    ]);

    const data = announcements.map((announcement) => ({
      id: announcement.id,
      title: announcement.title,
      body: announcement.body,
      category: announcement.category,
      publicationStatus: announcement.publicationStatus,
      publishedAt: announcement.publishedAt,
      createdById: announcement.createdById,
      updatedById: announcement.updatedById,
      createdAt: announcement.createdAt,
      updatedAt: announcement.updatedAt,
      createdBy: announcement.createdBy ? {
        id: announcement.createdBy.id,
        name: announcement.createdBy.name,
        email: announcement.createdBy.email,
      } : undefined,
      attachments: announcement.attachments.map((attachment) => ({
        id: attachment.id,
        fileName: attachment.fileName,
        mimeType: attachment.mimeType,
        fileSizeBytes: Number(attachment.fileSizeBytes),
        storageKey: attachment.storageKey,
        url: `/api/announcements/attachments/${attachment.id}`,
        createdAt: attachment.createdAt,
      })),
    }));

    return res.json({
      success: true,
      data,
      pagination: { page, limit, total, totalPages: Math.ceil(total / limit) },
    });
  } catch (error) {
    return next(error);
  }
});

app.use('/api/announcements', announcementRouter);
app.use('/api/admin/announcements', announcementRouter);
app.use('/api/notifications', notificationRouter);
app.use('/api/admin/notifications', adminNotificationRouter);
app.use('/api/qirat-schedules', qiratScheduleRouter);
app.use('/api/admin/qirat-schedules', qiratScheduleRouter);
app.use('/api/kitabs', kitabRouter);
app.use('/api/admin/kitabs', kitabRouter);
app.use('/api/material-files', materialFileRouter);
app.use('/api/admin/material-files', materialFileRouter);
app.use('/api/events', eventRouter);
app.use('/api/admin/events', eventRouter);
app.use('/api/profiles', deviceProfileRouter);
app.use('/api/dashboard', dashboardRouter);

app.use((error, req, res, next) => {
  if (res.headersSent) return next(error);

  if (error && error.code === 'R2_NOT_CONFIGURED') {
    return res.status(503).json({ success: false, message: 'Cloudflare R2 storage is not configured.' });
  }

  if (error && error.code && String(error.code).startsWith('P')) {
    return res.status(400).json({ success: false, message: 'Database operation could not be completed.' });
  }

  console.error(error);
  return res.status(500).json({ success: false, message: 'Internal server error.' });
});

module.exports = app;
