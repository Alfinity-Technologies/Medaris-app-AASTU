const express = require('express');
const prisma = require('../database/client');
const requireAdmin = require('../middleware/requireAdmin');
const { createSourceNotification } = require('../services/notificationService');

const router = express.Router();

function serializeFile(file) {
  return {
    id: file.id,
    fileName: file.fileName,
    fileRole: file.fileRole,
    mimeType: file.mimeType,
    fileSizeBytes: Number(file.fileSizeBytes),
    storageKey: file.storageKey,
    durationSeconds: file.durationSeconds,
    isAvailable: file.isAvailable,
    publicationStatus: file.publicationStatus,
    trackNumber: file.trackNumber,
    createdAt: file.createdAt,
    updatedAt: file.updatedAt,
  };
}

function serializeKitab(kitab) {
  return {
    id: kitab.id,
    title: kitab.title,
    description: kitab.description,
    category: kitab.category,
    authorName: kitab.authorName,
    teacherAdminId: kitab.teacherAdminId,
    uploadingAdminId: kitab.uploadingAdminId,
    isCurrent: kitab.isCurrent,
    publicationStatus: kitab.publicationStatus,
    publishedAt: kitab.publishedAt,
    createdAt: kitab.createdAt,
    updatedAt: kitab.updatedAt,
    teacher: kitab.teacher ? {
      id: kitab.teacher.id,
      name: kitab.teacher.name,
      email: kitab.teacher.email,
    } : null,
    files: (kitab.materialFiles || []).map(serializeFile),
  };
}

router.get('/current', async (req, res, next) => {
  try {
    const kitab = await prisma.kitab.findFirst({
      where: { isCurrent: true, publicationStatus: 'PUBLISHED' },
      include: { teacher: true, materialFiles: true },
    });

    return res.json({ success: true, data: kitab ? serializeKitab(kitab) : null });
  } catch (error) {
    return next(error);
  }
});

router.get('/previous', async (req, res, next) => {
  try {
    const kitabs = await prisma.kitab.findMany({
      where: { isCurrent: false, publicationStatus: 'PUBLISHED' },
      include: { teacher: true, materialFiles: true },
      orderBy: [{ publishedAt: 'desc' }, { createdAt: 'desc' }],
    });

    return res.json({ success: true, data: kitabs.map(serializeKitab) });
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

    const [kitabs, total] = await Promise.all([
      prisma.kitab.findMany({
        where,
        include: { teacher: true, materialFiles: true },
        orderBy: [{ isCurrent: 'desc' }, { publishedAt: 'desc' }, { createdAt: 'desc' }],
        skip: (page - 1) * limit,
        take: limit,
      }),
      prisma.kitab.count({ where }),
    ]);

    return res.json({
      success: true,
      data: kitabs.map(serializeKitab),
      pagination: { page, limit, total, totalPages: Math.ceil(total / limit) },
    });
  } catch (error) {
    return next(error);
  }
});

router.get('/:id', async (req, res, next) => {
  try {
    const kitab = await prisma.kitab.findFirst({
      where: { id: req.params.id, publicationStatus: 'PUBLISHED' },
      include: { teacher: true, materialFiles: true },
    });

    if (!kitab) {
      return res.status(404).json({ success: false, message: 'Kitab not found.' });
    }

    return res.json({ success: true, data: serializeKitab(kitab) });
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

    const [kitabs, total] = await Promise.all([
      prisma.kitab.findMany({
        where,
        include: { teacher: true, uploadingAdmin: true, materialFiles: true },
        orderBy: { updatedAt: 'desc' },
        skip: (page - 1) * limit,
        take: limit,
      }),
      prisma.kitab.count({ where }),
    ]);

    return res.json({
      success: true,
      data: kitabs.map(serializeKitab),
      pagination: { page, limit, total, totalPages: Math.ceil(total / limit) },
    });
  } catch (error) {
    return next(error);
  }
});

router.post('/', requireAdmin, async (req, res, next) => {
  try {
    const title = String(req.body.title || '').trim();
    const category = String(req.body.category || 'General').trim();

    if (!title) {
      return res.status(400).json({ success: false, message: 'title is required.' });
    }

    const publicationStatus = req.body.isCurrent ? 'PUBLISHED' :
      (['PUBLISHED', 'ARCHIVED'].includes(req.body.publicationStatus)
        ? req.body.publicationStatus
        : 'DRAFT');

    const kitab = await prisma.$transaction(async (tx) => {
      if (req.body.isCurrent) {
        await tx.kitab.updateMany({
          where: { isCurrent: true },
          data: { isCurrent: false },
        });
      }

      return tx.kitab.create({
        data: {
          title,
          description: req.body.description ? String(req.body.description).trim() : null,
          category,
          authorName: req.body.authorName ? String(req.body.authorName).trim() : null,
          teacherAdminId: req.body.teacherAdminId ? String(req.body.teacherAdminId).trim() : null,
          uploadingAdminId: req.admin.id,
          isCurrent: Boolean(req.body.isCurrent),
          publicationStatus,
          publishedAt: publicationStatus === 'PUBLISHED' ? new Date() : null,
        },
        include: { teacher: true, materialFiles: true },
      });
    });

    if (kitab.publicationStatus === 'PUBLISHED') {
      await createSourceNotification({
        notificationType: 'KITAB',
        sourceId: kitab.id,
        title: 'New Qirat material',
        body: kitab.title,
        createdById: req.admin.id,
      });
    }

    return res.status(201).json({ success: true, data: serializeKitab(kitab) });
  } catch (error) {
    return next(error);
  }
});

router.patch('/:id', requireAdmin, async (req, res, next) => {
  try {
    const existing = await prisma.kitab.findUnique({
      where: { id: req.params.id },
      include: { materialFiles: true, teacher: true },
    });

    if (!existing) {
      return res.status(404).json({ success: false, message: 'Kitab not found.' });
    }

    const data = {};
    if (req.body.title !== undefined) {
      const title = String(req.body.title).trim();
      if (!title) return res.status(400).json({ success: false, message: 'title cannot be empty.' });
      data.title = title;
    }
    if (req.body.description !== undefined) data.description = req.body.description ? String(req.body.description).trim() : null;
    if (req.body.category !== undefined) data.category = String(req.body.category).trim() || 'General';
    if (req.body.authorName !== undefined) data.authorName = req.body.authorName ? String(req.body.authorName).trim() : null;
    if (req.body.teacherAdminId !== undefined) data.teacherAdminId = req.body.teacherAdminId ? String(req.body.teacherAdminId).trim() : null;

    if (req.body.publicationStatus !== undefined) {
      if (!['DRAFT', 'PUBLISHED', 'ARCHIVED'].includes(req.body.publicationStatus)) {
        return res.status(400).json({ success: false, message: 'Invalid publicationStatus.' });
      }
      data.publicationStatus = req.body.publicationStatus;
      data.publishedAt = req.body.publicationStatus === 'PUBLISHED'
        ? existing.publishedAt || new Date()
        : existing.publishedAt;
    }

    if (req.body.isCurrent !== undefined) {
      data.isCurrent = Boolean(req.body.isCurrent);
      if (data.isCurrent) data.publicationStatus = 'PUBLISHED';
    }

    const kitab = await prisma.$transaction(async (tx) => {
      if (data.isCurrent) {
        await tx.kitab.updateMany({
          where: { isCurrent: true, id: { not: existing.id } },
          data: { isCurrent: false },
        });
      }

      return tx.kitab.update({
        where: { id: existing.id },
        data,
        include: { teacher: true, materialFiles: true },
      });
    });

    if (existing.publicationStatus !== 'PUBLISHED' && kitab.publicationStatus === 'PUBLISHED') {
      await createSourceNotification({
        notificationType: 'KITAB',
        sourceId: kitab.id,
        title: 'New Qirat material',
        body: kitab.title,
        createdById: req.admin.id,
      });
    }

    return res.json({ success: true, data: serializeKitab(kitab) });
  } catch (error) {
    return next(error);
  }
});

router.delete('/:id', requireAdmin, async (req, res, next) => {
  try {
    const existing = await prisma.kitab.findUnique({
      where: { id: req.params.id },
      include: { materialFiles: true },
    });

    if (!existing) {
      return res.status(404).json({ success: false, message: 'Kitab not found.' });
    }

    if (existing.materialFiles.length > 0) {
      return res.status(409).json({
        success: false,
        message: 'Delete or unpublish associated material files before archiving this kitab.',
      });
    }

    const archived = await prisma.kitab.update({
      where: { id: existing.id },
      data: { publicationStatus: 'ARCHIVED', isCurrent: false },
      include: { teacher: true, materialFiles: true },
    });

    return res.json({ success: true, data: serializeKitab(archived) });
  } catch (error) {
    return next(error);
  }
});

module.exports = router;
