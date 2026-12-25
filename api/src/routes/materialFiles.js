const express = require('express');
const multer = require('multer');
const prisma = require('../database/client');
const requireAdmin = require('../middleware/requireAdmin');
const r2 = require('../services/r2Storage');
const { createSourceNotification } = require('../services/notificationService');

const router = express.Router();
const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 100 * 1024 * 1024 },
});

const PDF_MIMES = new Set(['application/pdf']);
const AUDIO_MIMES = new Set([
  'audio/mpeg',
  'audio/mp4',
  'audio/aac',
  'audio/wav',
  'audio/x-wav',
  'audio/webm',
  'audio/ogg',
]);

function validateUpload(file, role) {
  if (!file) return 'file is required.';
  if (role === 'PDF' && (!PDF_MIMES.has(file.mimetype) || file.size > 25 * 1024 * 1024)) {
    return 'PDF uploads must use application/pdf and must not exceed 25 MB.';
  }
  if (role === 'AUDIO' && (!AUDIO_MIMES.has(file.mimetype) || file.size > 100 * 1024 * 1024)) {
    return 'Audio uploads must use a supported audio MIME type and must not exceed 100 MB.';
  }
  return null;
}

function serializeFile(file) {
  return {
    id: file.id,
    kitabId: file.kitabId,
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

router.get('/by-kitab/:kitabId', async (req, res, next) => {
  try {
    const files = await prisma.materialFile.findMany({
      where: {
        kitabId: req.params.kitabId,
        isAvailable: true,
        publicationStatus: 'PUBLISHED',
      },
      orderBy: [{ fileRole: 'asc' }, { trackNumber: 'asc' }, { createdAt: 'asc' }],
    });

    return res.json({ success: true, data: files.map(serializeFile) });
  } catch (error) {
    return next(error);
  }
});

router.get('/:id/download', async (req, res, next) => {
  try {
    const file = await prisma.materialFile.findFirst({
      where: { id: req.params.id, isAvailable: true, publicationStatus: 'PUBLISHED' },
    });

    if (!file) {
      return res.status(404).json({ success: false, message: 'File not found or unavailable.' });
    }

    const view = req.query.view === 'true';
    const result = await r2.getObject(file.storageKey);

    res.setHeader('Content-Type', file.mimeType);
    res.setHeader('Content-Length', result.body.length);
    res.setHeader(
      'Content-Disposition',
      `${view ? 'inline' : 'attachment'}; filename="${file.fileName.replace(/[^a-zA-Z0-9._ -]/g, '_')}"`,
    );

    return res.send(result.body);
  } catch (error) {
    return next(error);
  }
});

router.get('/:id/url', async (req, res, next) => {
  try {
    const file = await prisma.materialFile.findFirst({
      where: { id: req.params.id, isAvailable: true, publicationStatus: 'PUBLISHED' },
    });

    if (!file) {
      return res.status(404).json({ success: false, message: 'File not found or unavailable.' });
    }

    if (!r2.isConfigured()) {
      const base = `${req.protocol}://${req.get('host')}`;
      return res.json({
        success: true,
        data: {
          // Keep the fallback URL aligned with the mounted router. This path is
          // used when R2 is not configured (for example in local development).
          url: `${base}/api/material-files/${file.id}/download?view=true`,
          expiresIn: null,
        },
      });
    }

    const url = await r2.downloadUrl(file.storageKey);
    return res.json({ success: true, data: { url, expiresIn: Number(process.env.R2_SIGNED_URL_TTL_SECONDS || 900) } });
  } catch (error) {
    return next(error);
  }
});

router.post('/:kitabId/:role', requireAdmin, upload.single('file'), async (req, res, next) => {
  try {
    const role = String(req.params.role).toUpperCase();
    if (!['PDF', 'AUDIO'].includes(role)) {
      return res.status(400).json({ success: false, message: 'role must be PDF or AUDIO.' });
    }

    const validationError = validateUpload(req.file, role);
    if (validationError) {
      return res.status(400).json({ success: false, message: validationError });
    }

    const kitab = await prisma.kitab.findUnique({ where: { id: req.params.kitabId } });
    if (!kitab) {
      return res.status(404).json({ success: false, message: 'Kitab not found.' });
    }

    if (role === 'PDF') {
      const existingPdf = await prisma.materialFile.findFirst({
        where: { kitabId: kitab.id, fileRole: 'PDF' },
      });
      if (existingPdf) {
        return res.status(409).json({ success: false, message: 'A PDF already exists. Replace or delete it before uploading another.' });
      }
    }

    const key = r2.storageKey(`qirat/${role.toLowerCase()}`, kitab.id, req.file.originalname);

    await r2.putFile({
      key,
      body: req.file.buffer,
      mimeType: req.file.mimetype,
      contentLength: req.file.size,
    });

    try {
      const publicationStatus = req.body.publicationStatus === 'PUBLISHED' ? 'PUBLISHED' : 'DRAFT';
      const durationSeconds = req.body.durationSeconds ? Number(req.body.durationSeconds) : null;
      const trackNumber = req.body.trackNumber ? Number(req.body.trackNumber) : null;

      const file = await prisma.materialFile.create({
        data: {
          kitabId: kitab.id,
          uploadingAdminId: req.admin.id,
          fileName: req.file.originalname,
          fileRole: role,
          mimeType: req.file.mimetype,
          fileSizeBytes: BigInt(req.file.size),
          storageKey: key,
          durationSeconds: role === 'AUDIO' && durationSeconds > 0 ? durationSeconds : null,
          trackNumber: role === 'AUDIO' && trackNumber > 0 ? trackNumber : null,
          isAvailable: true,
          publicationStatus,
        },
      });

      if (publicationStatus === 'PUBLISHED') {
        await createSourceNotification({
          notificationType: 'KITAB',
          sourceId: kitab.id,
          title: 'New Qirat material',
          body: `${kitab.title}: ${file.fileName}`,
          createdById: req.admin.id,
        });
      }

      return res.status(201).json({ success: true, data: serializeFile(file) });
    } catch (error) {
      await r2.deleteFile(key).catch(() => {});
      throw error;
    }
  } catch (error) {
    return next(error);
  }
});

router.put('/:id', requireAdmin, upload.single('file'), async (req, res, next) => {
  try {
    const existing = await prisma.materialFile.findUnique({
      where: { id: req.params.id },
      include: { kitab: true },
    });

    if (!existing) {
      return res.status(404).json({ success: false, message: 'Material file not found.' });
    }

    if (!req.file) {
      return res.status(400).json({ success: false, message: 'file is required.' });
    }

    const validationError = validateUpload(req.file, existing.fileRole);
    if (validationError) {
      return res.status(400).json({ success: false, message: validationError });
    }

    const newKey = r2.storageKey(`qirat/${existing.fileRole.toLowerCase()}`, existing.kitabId, req.file.originalname);

    await r2.putFile({
      key: newKey,
      body: req.file.buffer,
      mimeType: req.file.mimetype,
      contentLength: req.file.size,
    });

    try {
      const durationSeconds = req.body.durationSeconds ? Number(req.body.durationSeconds) : existing.durationSeconds;
      const trackNumber = req.body.trackNumber ? Number(req.body.trackNumber) : existing.trackNumber;

      const updated = await prisma.materialFile.update({
        where: { id: existing.id },
        data: {
          fileName: req.file.originalname,
          mimeType: req.file.mimetype,
          fileSizeBytes: BigInt(req.file.size),
          storageKey: newKey,
          durationSeconds: existing.fileRole === 'AUDIO' && durationSeconds > 0 ? durationSeconds : null,
          trackNumber: existing.fileRole === 'AUDIO' && trackNumber > 0 ? trackNumber : null,
          isAvailable: true,
          publicationStatus: req.body.publicationStatus === 'PUBLISHED'
            ? 'PUBLISHED'
            : req.body.publicationStatus === 'ARCHIVED'
              ? 'ARCHIVED'
              : existing.publicationStatus,
        },
      });

      await r2.deleteFile(existing.storageKey).catch(() => {});

      if (existing.publicationStatus !== 'PUBLISHED' && updated.publicationStatus === 'PUBLISHED') {
        await createSourceNotification({
          notificationType: 'KITAB',
          sourceId: existing.kitabId,
          title: 'New Qirat material',
          body: `${existing.kitab.title}: ${updated.fileName}`,
          createdById: req.admin.id,
        });
      }

      return res.json({ success: true, data: serializeFile(updated) });
    } catch (error) {
      await r2.deleteFile(newKey).catch(() => {});
      throw error;
    }
  } catch (error) {
    return next(error);
  }
});

router.delete('/:id', requireAdmin, async (req, res, next) => {
  try {
    const file = await prisma.materialFile.findUnique({ where: { id: req.params.id } });
    if (!file) {
      return res.status(404).json({ success: false, message: 'Material file not found.' });
    }

    await r2.deleteFile(file.storageKey);
    await prisma.materialFile.delete({ where: { id: file.id } });

    return res.json({ success: true, message: 'Material file deleted.' });
  } catch (error) {
    return next(error);
  }
});

module.exports = router;
