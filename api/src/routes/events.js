const express = require('express');
const multer = require('multer');
const prisma = require('../database/client');
const requireAdmin = require('../middleware/requireAdmin');
const r2 = require('../services/r2Storage');
const { createSourceNotification } = require('../services/notificationService');

const router = express.Router();
const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 10 * 1024 * 1024 },
});

const CATEGORY_MAP = {
  MUHADERA: 'MUHADERA',
  WELCOME: 'WELCOME',
  FAREWELL: 'FAREWELL',
  GENERAL: 'GENERAL',
  'WELCOME FOR FRESH STUDENTS': 'WELCOME',
  'FAREWELL / GC': 'FAREWELL',
  'OTHER EVENTS': 'GENERAL',
};

function serializeEvent(event) {
  return {
    id: event.id,
    title: event.title,
    description: event.description,
    eventType: event.eventType,
    category: event.eventType === 'WELCOME' ? 'Welcome for Fresh Students' :
      event.eventType === 'FAREWELL' ? 'Farewell / GC' :
        event.eventType === 'MUHADERA' ? 'Muhadera' : 'Other Events',
    startsAt: event.startsAt,
    endsAt: event.endsAt,
    location: event.location,
    publicationStatus: event.publicationStatus,
    publishedAt: event.publishedAt,
    poster: event.posterStorageKey ? {
      fileName: event.posterFileName,
      mimeType: event.posterMimeType,
      fileSizeBytes: Number(event.posterFileSizeBytes),
      storageKey: event.posterStorageKey,
      url: `/api/events/${event.id}/poster`,
    } : null,
    createdById: event.createdById,
    createdAt: event.createdAt,
    updatedAt: event.updatedAt,
  };
}

function parseCategory(value) {
  const normalized = String(value || 'GENERAL').trim().toUpperCase();
  return CATEGORY_MAP[normalized] || null;
}

router.get('/', async (req, res, next) => {
  try {
    const page = Math.max(Number(req.query.page) || 1, 1);
    const limit = Math.min(Math.max(Number(req.query.limit) || 20, 1), 100);
    const category = req.query.category ? parseCategory(req.query.category) : null;

    const where = { publicationStatus: 'PUBLISHED' };
    if (category) where.eventType = category;

    const [events, total] = await Promise.all([
      prisma.event.findMany({
        where,
        orderBy: [{ startsAt: 'asc' }],
        skip: (page - 1) * limit,
        take: limit,
      }),
      prisma.event.count({ where }),
    ]);

    return res.json({
      success: true,
      data: events.map(serializeEvent),
      pagination: { page, limit, total, totalPages: Math.ceil(total / limit) },
    });
  } catch (error) {
    return next(error);
  }
});

router.get('/admin/all', requireAdmin, async (req, res, next) => {
  try {
    const page = Math.max(Number(req.query.page) || 1, 1);
    const limit = Math.min(Math.max(Number(req.query.limit) || 20, 1), 100);
    const status = String(req.query.status || '').trim().toUpperCase();
    const where = {};
    if (['DRAFT', 'PUBLISHED', 'ARCHIVED'].includes(status)) {
      where.publicationStatus = status;
    }

    const [events, total] = await Promise.all([
      prisma.event.findMany({
        where,
        orderBy: [{ startsAt: 'asc' }, { updatedAt: 'desc' }],
        skip: (page - 1) * limit,
        take: limit,
      }),
      prisma.event.count({ where }),
    ]);

    return res.json({
      success: true,
      data: events.map(serializeEvent),
      pagination: { page, limit, total, totalPages: Math.ceil(total / limit) },
    });
  } catch (error) {
    return next(error);
  }
});

router.get('/upcoming', async (req, res, next) => {
  try {
    const events = await prisma.event.findMany({
      where: { publicationStatus: 'PUBLISHED', startsAt: { gte: new Date() } },
      orderBy: [{ startsAt: 'asc' }],
    });
    return res.json({ success: true, data: events.map(serializeEvent) });
  } catch (error) {
    return next(error);
  }
});

router.get('/past', async (req, res, next) => {
  try {
    const events = await prisma.event.findMany({
      where: { publicationStatus: 'PUBLISHED', endsAt: { lt: new Date() } },
      orderBy: [{ startsAt: 'desc' }],
    });
    return res.json({ success: true, data: events.map(serializeEvent) });
  } catch (error) {
    return next(error);
  }
});

router.get('/admin/all', requireAdmin, async (req, res, next) => {
  try {
    const page = Math.max(Number(req.query.page) || 1, 1);
    const limit = Math.min(Math.max(Number(req.query.limit) || 20, 1), 100);
    const status = String(req.query.status || '').trim().toUpperCase();
    const where = {};

    if (['DRAFT', 'PUBLISHED', 'ARCHIVED'].includes(status)) {
      where.publicationStatus = status;
    }

    const [events, total] = await Promise.all([
      prisma.event.findMany({
        where,
        orderBy: [{ startsAt: 'asc' }, { updatedAt: 'desc' }],
        skip: (page - 1) * limit,
        take: limit,
      }),
      prisma.event.count({ where }),
    ]);

    return res.json({
      success: true,
      data: events.map(serializeEvent),
      pagination: { page, limit, total, totalPages: Math.ceil(total / limit) },
    });
  } catch (error) {
    return next(error);
  }
});

router.get('/:id/poster', async (req, res, next) => {
  try {
    const event = await prisma.event.findFirst({
      where: { id: req.params.id, publicationStatus: 'PUBLISHED' },
      select: {
        posterFileName: true,
        posterMimeType: true,
        posterStorageKey: true,
      },
    });

    if (!event?.posterStorageKey) {
      return res.status(404).json({ success: false, message: 'Event poster not found.' });
    }

    const result = await r2.getObject(event.posterStorageKey);
    res.setHeader('Content-Type', event.posterMimeType || result.mimeType);
    res.setHeader('Content-Length', result.body.length);
    res.setHeader(
      'Content-Disposition',
      `inline; filename="${String(event.posterFileName || 'poster').replace(/[^a-zA-Z0-9._ -]/g, '_')}"`,
    );
    return res.send(result.body);
  } catch (error) {
    return next(error);
  }
});

router.get('/:id', async (req, res, next) => {
  try {
    const event = await prisma.event.findFirst({
      where: { id: req.params.id, publicationStatus: 'PUBLISHED' },
    });

    if (!event) {
      return res.status(404).json({ success: false, message: 'Event not found.' });
    }

    return res.json({ success: true, data: serializeEvent(event) });
  } catch (error) {
    return next(error);
  }
});

router.post('/', requireAdmin, upload.single('poster'), async (req, res, next) => {
  try {
    const title = String(req.body.title || '').trim();
    const description = String(req.body.description || '').trim();
    const location = String(req.body.location || '').trim();
    const eventType = parseCategory(req.body.category || req.body.eventType);
    const startsAt = new Date(req.body.startsAt);
    const endsAt = new Date(req.body.endsAt);

    if (!title || !description || !location || !eventType) {
      return res.status(400).json({ success: false, message: 'title, description, location, and category are required.' });
    }
    if (Number.isNaN(startsAt.getTime()) || Number.isNaN(endsAt.getTime()) || endsAt <= startsAt) {
      return res.status(400).json({ success: false, message: 'startsAt and endsAt must be valid ISO timestamps and endsAt must follow startsAt.' });
    }

    if (req.file && (!req.file.mimetype.startsWith('image/') || req.file.size > 10 * 1024 * 1024)) {
      return res.status(400).json({ success: false, message: 'Poster must be an image no larger than 10 MB.' });
    }

    let poster = null;
    if (req.file) {
      if (!r2.isConfigured()) {
        return res.status(503).json({ success: false, message: 'Cloudflare R2 storage is not configured.' });
      }
      poster = {
        fileName: req.file.originalname,
        mimeType: req.file.mimetype,
        size: req.file.size,
        key: r2.storageKey('events/posters', 'pending', req.file.originalname),
      };
      await r2.putFile({ key: poster.key, body: req.file.buffer, mimeType: poster.mimeType, contentLength: poster.size });
    }

    try {
      const event = await prisma.event.create({
        data: {
          title,
          description,
          eventType,
          startsAt,
          endsAt,
          location,
          publicationStatus: 'DRAFT',
          posterFileName: poster?.fileName || null,
          posterMimeType: poster?.mimeType || null,
          posterFileSizeBytes: poster ? BigInt(poster.size) : null,
          posterStorageKey: poster?.key || null,
          createdById: req.admin.id,
        },
      });

      return res.status(201).json({ success: true, data: serializeEvent(event) });
    } catch (error) {
      if (poster) await r2.deleteFile(poster.key).catch(() => {});
      throw error;
    }
  } catch (error) {
    return next(error);
  }
});

router.patch('/:id', requireAdmin, upload.single('poster'), async (req, res, next) => {
  try {
    const existing = await prisma.event.findUnique({ where: { id: req.params.id } });
    if (!existing) return res.status(404).json({ success: false, message: 'Event not found.' });

    const data = {};
    if (req.body.title !== undefined) data.title = String(req.body.title).trim();
    if (req.body.description !== undefined) data.description = String(req.body.description).trim();
    if (req.body.location !== undefined) data.location = String(req.body.location).trim();

    if (req.body.category !== undefined || req.body.eventType !== undefined) {
      const category = parseCategory(req.body.category || req.body.eventType);
      if (!category) return res.status(400).json({ success: false, message: 'Invalid event category.' });
      data.eventType = category;
    }

    if (req.body.startsAt !== undefined) data.startsAt = new Date(req.body.startsAt);
    if (req.body.endsAt !== undefined) data.endsAt = new Date(req.body.endsAt);

    const startsAt = data.startsAt || existing.startsAt;
    const endsAt = data.endsAt || existing.endsAt;
    if (Number.isNaN(startsAt.getTime()) || Number.isNaN(endsAt.getTime()) || endsAt <= startsAt) {
      return res.status(400).json({ success: false, message: 'Invalid event times.' });
    }

    let poster = null;
    if (req.file) {
      if (!req.file.mimetype.startsWith('image/') || req.file.size > 10 * 1024 * 1024) {
        return res.status(400).json({ success: false, message: 'Poster must be an image no larger than 10 MB.' });
      }
      if (!r2.isConfigured()) return res.status(503).json({ success: false, message: 'Cloudflare R2 storage is not configured.' });

      poster = {
        fileName: req.file.originalname,
        mimeType: req.file.mimetype,
        size: req.file.size,
        key: r2.storageKey('events/posters', existing.id, req.file.originalname),
      };
      await r2.putFile({ key: poster.key, body: req.file.buffer, mimeType: poster.mimeType, contentLength: poster.size });
      data.posterFileName = poster.fileName;
      data.posterMimeType = poster.mimeType;
      data.posterFileSizeBytes = BigInt(poster.size);
      data.posterStorageKey = poster.key;
    }

    try {
      const event = await prisma.event.update({ where: { id: existing.id }, data });
      if (poster?.key && existing.posterStorageKey && existing.posterStorageKey !== poster.key) {
        await r2.deleteFile(existing.posterStorageKey).catch(() => {});
      }
      return res.json({ success: true, data: serializeEvent(event) });
    } catch (error) {
      if (poster) await r2.deleteFile(poster.key).catch(() => {});
      throw error;
    }
  } catch (error) {
    return next(error);
  }
});

router.post('/:id/publish', requireAdmin, async (req, res, next) => {
  try {
    const existing = await prisma.event.findUnique({ where: { id: req.params.id } });
    if (!existing) return res.status(404).json({ success: false, message: 'Event not found.' });

    if (existing.publicationStatus === 'PUBLISHED') {
      return res.json({ success: true, data: serializeEvent(existing) });
    }

    const event = await prisma.$transaction(async (tx) => {
      const published = await tx.event.update({
        where: { id: existing.id },
        data: { publicationStatus: 'PUBLISHED', publishedAt: new Date() },
      });

      await createSourceNotification({
        client: tx,
        notificationType: 'EVENT',
        sourceId: published.id,
        title: 'New campus event',
        body: published.title,
        createdById: req.admin.id,
      });

      return published;
    });

    return res.json({ success: true, data: serializeEvent(event) });
  } catch (error) {
    return next(error);
  }
});

router.delete('/:id', requireAdmin, async (req, res, next) => {
  try {
    const existing = await prisma.event.findUnique({ where: { id: req.params.id } });
    if (!existing) return res.status(404).json({ success: false, message: 'Event not found.' });

    const event = await prisma.event.update({
      where: { id: existing.id },
      data: { publicationStatus: 'ARCHIVED' },
    });

    return res.json({ success: true, data: serializeEvent(event) });
  } catch (error) {
    return next(error);
  }
});

module.exports = router;
