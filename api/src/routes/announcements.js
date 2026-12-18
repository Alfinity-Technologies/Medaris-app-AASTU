const express = require('express');
const multer = require('multer');
const prisma = require('../database/client');
const requireAdmin = require('../middleware/requireAdmin');
const { createSourceNotification } = require('../services/notificationService');
const r2 = require('../services/r2Storage');

const router = express.Router();
const attachmentUpload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 25 * 1024 * 1024 },
});

function serializeAttachment(attachment) {
  return {
    id: attachment.id,
    fileName: attachment.fileName,
    mimeType: attachment.mimeType,
    fileSizeBytes: Number(attachment.fileSizeBytes),
    storageKey: attachment.storageKey,
    url: `/api/announcements/attachments/${attachment.id}`,
    createdAt: attachment.createdAt,
  };
}

function serializeAnnouncement(announcement) {
  return {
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
    attachments: (announcement.attachments || []).map(serializeAttachment),
  };
}

function parseAttachments(input) {
  if (!Array.isArray(input)) {
    return [];
  }

  return input.map((attachment) => ({
    fileName: String(attachment.fileName || '').trim(),
    mimeType: String(attachment.mimeType || '').trim(),
    fileSizeBytes: BigInt(Number(attachment.fileSizeBytes || 0)),
    storageKey: String(attachment.storageKey || '').trim(),
  })).filter((attachment) =>
    attachment.fileName && attachment.mimeType && attachment.fileSizeBytes >= 0n && attachment.storageKey,
  );
}

router.get('/latest', async (req, res, next) => {
  try {
    const limit = Math.min(Math.max(Number(req.query.limit) || 5, 1), 50);

    const announcements = await prisma.announcement.findMany({
      where: { publicationStatus: 'PUBLISHED' },
      include: { attachments: true, createdBy: true },
      orderBy: [{ publishedAt: 'desc' }, { createdAt: 'desc' }],
      take: limit,
    });

    return res.json({
      success: true,
      data: announcements.map(serializeAnnouncement),
    });
  } catch (error) {
    return next(error);
  }
});

router.get('/attachments/:attachmentId', async (req, res, next) => {
  try {
    const attachment = await prisma.announcementAttachment.findFirst({
      where: { id: req.params.attachmentId },
      include: { announcement: { select: { publicationStatus: true } } },
    });

    if (!attachment || attachment.announcement.publicationStatus !== 'PUBLISHED') {
      return res.status(404).json({ success: false, message: 'Announcement attachment not found.' });
    }

    const result = await r2.getObject(attachment.storageKey);
    res.setHeader('Content-Type', attachment.mimeType);
    res.setHeader('Content-Length', result.body.length);
    res.setHeader('Content-Disposition', `attachment; filename="${attachment.fileName.replace(/[^a-zA-Z0-9._ -]/g, '_')}"`);
    res.setHeader('X-Content-Type-Options', 'nosniff');
    return res.send(result.body);
  } catch (error) {
    return next(error);
  }
});

router.get('/', async (req, res, next) => {
  try {
    const page = Math.max(Number(req.query.page) || 1, 1);
    const limit = Math.min(Math.max(Number(req.query.limit) || 20, 1), 100);
    const category = String(req.query.category || '').trim();

    const where = { publicationStatus: 'PUBLISHED' };
    if (category) {
      where.category = { contains: category, mode: 'insensitive' };
    }

    const [announcements, total] = await Promise.all([
      prisma.announcement.findMany({
        where,
        include: { attachments: true, createdBy: true },
        orderBy: [{ publishedAt: 'desc' }, { createdAt: 'desc' }],
        skip: (page - 1) * limit,
        take: limit,
      }),
      prisma.announcement.count({ where }),
    ]);

    return res.json({
      success: true,
      data: announcements.map(serializeAnnouncement),
      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    });
  } catch (error) {
    return next(error);
  }
});

router.get('/:id', async (req, res, next) => {
  try {
    const announcement = await prisma.announcement.findFirst({
      where: { id: req.params.id, publicationStatus: 'PUBLISHED' },
      include: { attachments: true, createdBy: true },
    });

    if (!announcement) {
      return res.status(404).json({ success: false, message: 'Announcement not found.' });
    }

    return res.json({ success: true, data: serializeAnnouncement(announcement) });
  } catch (error) {
    return next(error);
  }
});

router.get('/admin/all', requireAdmin, async (req, res, next) => {
  try {
    const page = Math.max(Number(req.query.page) || 1, 1);
    const limit = Math.min(Math.max(Number(req.query.limit) || 20, 1), 100);
    const category = String(req.query.category || '').trim();
    const status = String(req.query.status || '').trim().toUpperCase();

    const where = {};
    if (category) {
      where.category = { contains: category, mode: 'insensitive' };
    }
    if (['DRAFT', 'PUBLISHED', 'ARCHIVED'].includes(status)) {
      where.publicationStatus = status;
    }

    const [announcements, total] = await Promise.all([
      prisma.announcement.findMany({
        where,
        include: { attachments: true, createdBy: true },
        orderBy: [{ updatedAt: 'desc' }],
        skip: (page - 1) * limit,
        take: limit,
      }),
      prisma.announcement.count({ where }),
    ]);

    return res.json({
      success: true,
      data: announcements.map(serializeAnnouncement),
      pagination: { page, limit, total, totalPages: Math.ceil(total / limit) },
    });
  } catch (error) {
    return next(error);
  }
});

router.post('/', requireAdmin, async (req, res, next) => {
  try {
    const title = String(req.body.title || '').trim();
    const body = String(req.body.body || '').trim();
    const category = String(req.body.category || '').trim();

    if (!title || !body || !category) {
      return res.status(400).json({ success: false, message: 'Title, body, and category are required.' });
    }

    const attachments = parseAttachments(req.body.attachments);

    const announcement = await prisma.announcement.create({
      data: {
        title,
        body,
        category,
        publicationStatus: 'DRAFT',
        createdById: req.admin.id,
        attachments: attachments.length ? { create: attachments } : undefined,
      },
      include: { attachments: true, createdBy: true },
    });

    return res.status(201).json({ success: true, data: serializeAnnouncement(announcement) });
  } catch (error) {
    return next(error);
  }
});

router.post('/:id/attachments', requireAdmin, attachmentUpload.single('file'), async (req, res, next) => {
  try {
    const announcement = await prisma.announcement.findUnique({ where: { id: req.params.id } });
    if (!announcement) {
      return res.status(404).json({ success: false, message: 'Announcement not found.' });
    }
    if (!req.file) {
      return res.status(400).json({ success: false, message: 'file is required.' });
    }
    if (!r2.isConfigured()) {
      return res.status(503).json({ success: false, message: 'Cloudflare R2 storage is not configured.' });
    }

    const fileName = String(req.file.originalname || 'file').slice(0, 255);
    const key = r2.storageKey('announcements/attachments', announcement.id, fileName);
    await r2.putFile({
      key,
      body: req.file.buffer,
      mimeType: req.file.mimetype,
      contentLength: req.file.size,
    });

    try {
      const attachment = await prisma.announcementAttachment.create({
        data: {
          announcementId: announcement.id,
          fileName,
          mimeType: req.file.mimetype,
          fileSizeBytes: BigInt(req.file.size),
          storageKey: key,
        },
      });

      return res.status(201).json({ success: true, data: serializeAttachment(attachment) });
    } catch (error) {
      try {
        await r2.deleteFile(key);
      } catch (cleanupError) {
        console.error('Failed to remove an unreferenced R2 announcement attachment.', {
          name: cleanupError.name,
          code: cleanupError.Code || cleanupError.code,
        });
      }
      throw error;
    }
  } catch (error) {
    return next(error);
  }
});

router.delete('/:id/attachments/:attachmentId', requireAdmin, async (req, res, next) => {
  try {
    const attachment = await prisma.announcementAttachment.findFirst({
      where: {
        id: req.params.attachmentId,
        announcementId: req.params.id,
      },
    });

    if (!attachment) {
      return res.status(404).json({ success: false, message: 'Announcement attachment not found.' });
    }

    await r2.deleteFile(attachment.storageKey);
    await prisma.announcementAttachment.delete({ where: { id: attachment.id } });
    return res.json({ success: true, message: 'Announcement attachment deleted.' });
  } catch (error) {
    return next(error);
  }
});

router.patch('/:id', requireAdmin, async (req, res, next) => {
  try {
    const existing = await prisma.announcement.findUnique({
      where: { id: req.params.id },
      include: { attachments: true },
    });

    if (!existing) {
      return res.status(404).json({ success: false, message: 'Announcement not found.' });
    }

    const data = { updatedById: req.admin.id };

    if (req.body.title !== undefined) data.title = String(req.body.title).trim();
    if (req.body.body !== undefined) data.body = String(req.body.body).trim();
    if (req.body.category !== undefined) data.category = String(req.body.category).trim();

    if (!data.title && data.title !== undefined || data.title === '') {
      return res.status(400).json({ success: false, message: 'Title cannot be empty.' });
    }
    if (data.body === '') {
      return res.status(400).json({ success: false, message: 'Body cannot be empty.' });
    }
    if (data.category === '') {
      return res.status(400).json({ success: false, message: 'Category cannot be empty.' });
    }

    const attachments = req.body.attachments === undefined ? null : parseAttachments(req.body.attachments);

    const announcement = await prisma.$transaction(async (tx) => {
      if (attachments !== null) {
        await tx.announcementAttachment.deleteMany({
          where: { announcementId: existing.id },
        });

        if (attachments.length) {
          await tx.announcementAttachment.createMany({
            data: attachments.map((attachment) => ({
              ...attachment,
              announcementId: existing.id,
            })),
          });
        }
      }

      return tx.announcement.update({
        where: { id: existing.id },
        data,
        include: { attachments: true, createdBy: true },
      });
    });

    return res.json({ success: true, data: serializeAnnouncement(announcement) });
  } catch (error) {
    return next(error);
  }
});

router.post('/:id/publish', requireAdmin, async (req, res, next) => {
  try {
    const announcement = await prisma.announcement.findUnique({
      where: { id: req.params.id },
      include: { createdBy: true },
    });

    if (!announcement) {
      return res.status(404).json({ success: false, message: 'Announcement not found.' });
    }

    if (announcement.publicationStatus === 'PUBLISHED') {
      return res.json({ success: true, data: serializeAnnouncement(announcement) });
    }

    const published = await prisma.$transaction(async (tx) => {
      const updated = await tx.announcement.update({
        where: { id: announcement.id },
        data: {
          publicationStatus: 'PUBLISHED',
          publishedAt: new Date(),
          updatedById: req.admin.id,
        },
        include: { attachments: true, createdBy: true },
      });

      await createSourceNotification({
        client: tx,
        notificationType: 'ANNOUNCEMENT',
        sourceId: updated.id,
        title: updated.title,
        body: updated.body,
        createdById: req.admin.id,
      });

      return updated;
    });

    return res.json({ success: true, data: serializeAnnouncement(published) });
  } catch (error) {
    return next(error);
  }
});

router.delete('/:id', requireAdmin, async (req, res, next) => {
  try {
    const announcement = await prisma.announcement.findUnique({
      where: { id: req.params.id },
    });

    if (!announcement) {
      return res.status(404).json({ success: false, message: 'Announcement not found.' });
    }

    const archived = await prisma.announcement.update({
      where: { id: announcement.id },
      data: {
        publicationStatus: 'ARCHIVED',
        updatedById: req.admin.id,
      },
      include: { attachments: true, createdBy: true },
    });

    return res.json({ success: true, data: serializeAnnouncement(archived) });
  } catch (error) {
    return next(error);
  }
});

module.exports = router;
