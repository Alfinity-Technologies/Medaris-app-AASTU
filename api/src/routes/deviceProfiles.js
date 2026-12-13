const express = require('express');
const multer = require('multer');
const r2 = require('../services/r2Storage');
const prisma = require('../database/client');
const { findAuthorizedInstallation } = require('../services/deviceInstallationAuth');

const router = express.Router();
const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 5 * 1024 * 1024 },
});

function serializeProfile(installation) {
  return {
    installationUuid: installation.installationUuid,
    profileName: installation.profileName,
    profilePictureStorageKey: installation.profilePictureStorageKey,
    languageCode: installation.languageCode,
    platform: installation.platform,
    preferences: {
      notificationsEnabled: installation.notificationEnabled,
      announcements: installation.announcementNotificationsEnabled,
      kitabs: installation.kitabNotificationsEnabled,
      events: installation.eventNotificationsEnabled,
    },
  };
}

router.get('/', async (req, res, next) => {
  try {
    const result = await findAuthorizedInstallation(req);
    if (result.error) return res.status(result.status).json({ success: false, message: result.error });

    return res.json({ success: true, data: serializeProfile(result.installation) });
  } catch (error) {
    return next(error);
  }
});

router.patch('/', async (req, res, next) => {
  try {
    const result = await findAuthorizedInstallation(req);
    if (result.error) return res.status(result.status).json({ success: false, message: result.error });

    const data = {};
    if (req.body.profileName !== undefined) {
      data.profileName = req.body.profileName ? String(req.body.profileName).trim().slice(0, 200) : null;
    }

    if (req.body.languageCode !== undefined) {
      const languageCode = String(req.body.languageCode).trim().toLowerCase();
      if (!['en', 'am'].includes(languageCode)) {
        return res.status(400).json({ success: false, message: 'languageCode must be en or am.' });
      }
      data.languageCode = languageCode;
    }

    const preferences = req.body.preferences || req.body.notificationPreferences;
    if (preferences) {
      if (preferences.notificationsEnabled !== undefined) data.notificationEnabled = Boolean(preferences.notificationsEnabled);
      if (preferences.announcements !== undefined) data.announcementNotificationsEnabled = Boolean(preferences.announcements);
      if (preferences.kitabs !== undefined) data.kitabNotificationsEnabled = Boolean(preferences.kitabs);
      if (preferences.events !== undefined) data.eventNotificationsEnabled = Boolean(preferences.events);
    }

    const installation = await prisma.deviceInstallation.update({
      where: { id: result.installation.id },
      data,
    });

    return res.json({ success: true, data: serializeProfile(installation) });
  } catch (error) {
    return next(error);
  }
});

router.put('/picture', upload.single('file'), async (req, res, next) => {
  try {
    const result = await findAuthorizedInstallation(req);
    if (result.error) return res.status(result.status).json({ success: false, message: result.error });

    if (!req.file) return res.status(400).json({ success: false, message: 'file is required.' });
    if (!req.file.mimetype.startsWith('image/') || req.file.size > 5 * 1024 * 1024) {
      return res.status(400).json({ success: false, message: 'Profile picture must be an image no larger than 5 MB.' });
    }
    if (!r2.isConfigured()) {
      return res.status(503).json({ success: false, message: 'Cloudflare R2 storage is not configured.' });
    }

    const key = r2.storageKey('profiles/pictures', result.installation.id, req.file.originalname);

    await r2.putFile({
      key,
      body: req.file.buffer,
      mimeType: req.file.mimetype,
      contentLength: req.file.size,
    });

    try {
      const updated = await prisma.deviceInstallation.update({
        where: { id: result.installation.id },
        data: { profilePictureStorageKey: key },
      });

      if (result.installation.profilePictureStorageKey && result.installation.profilePictureStorageKey !== key) {
        await r2.deleteFile(result.installation.profilePictureStorageKey).catch(() => {});
      }

      return res.json({ success: true, data: serializeProfile(updated) });
    } catch (error) {
      await r2.deleteFile(key).catch(() => {});
      throw error;
    }
  } catch (error) {
    return next(error);
  }
});

router.delete('/picture', async (req, res, next) => {
  try {
    const result = await findAuthorizedInstallation(req);
    if (result.error) return res.status(result.status).json({ success: false, message: result.error });

    if (result.installation.profilePictureStorageKey) {
      await r2.deleteFile(result.installation.profilePictureStorageKey).catch(() => {});
    }

    const updated = await prisma.deviceInstallation.update({
      where: { id: result.installation.id },
      data: { profilePictureStorageKey: null },
    });

    return res.json({ success: true, data: serializeProfile(updated) });
  } catch (error) {
    return next(error);
  }
});

router.get('/picture', async (req, res, next) => {
  try {
    const result = await findAuthorizedInstallation(req);
    if (result.error) return res.status(result.status).json({ success: false, message: result.error });

    if (!result.installation.profilePictureStorageKey) {
      return res.status(404).json({ success: false, message: 'Profile picture not found.' });
    }

    const url = await r2.downloadUrl(result.installation.profilePictureStorageKey);
    return res.json({ success: true, data: { url } });
  } catch (error) {
    return next(error);
  }
});

module.exports = router;
