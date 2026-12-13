const express = require('express');
const prisma = require('../database/client');
const requireAdmin = require('../middleware/requireAdmin');
const { createSourceNotification } = require('../services/notificationService');

const router = express.Router();

router.post('/', requireAdmin, async (req, res, next) => {
  try {
    const title = String(req.body.title || '').trim();
    const body = String(req.body.body || '').trim();
    const notificationType = String(req.body.notificationType || '').trim().toUpperCase();
    const sourceId = String(req.body.sourceId || '').trim();

    if (!title || !body || !sourceId) {
      return res.status(400).json({ success: false, message: 'Title, body, and sourceId are required.' });
    }

    if (!['ANNOUNCEMENT', 'KITAB', 'EVENT', 'SCHEDULE'].includes(notificationType)) {
      return res.status(400).json({ success: false, message: 'notificationType must be ANNOUNCEMENT, KITAB, or EVENT.' });
    }

    const sourceField = {
      ANNOUNCEMENT: 'announcement',
      KITAB: 'kitab',
      EVENT: 'event',
      SCHEDULE: 'qiratSchedule',
    }[notificationType];

    const source = await prisma[sourceField].findUnique({ where: { id: sourceId } });
    if (!source) {
      return res.status(404).json({ success: false, message: 'Notification source not found.' });
    }

    const notification = await createSourceNotification({
      notificationType,
      sourceId,
      title,
      body,
      createdById: req.admin.id,
    });

    return res.status(201).json({
      success: true,
      data: {
        id: notification.id,
        title: notification.title,
        body: notification.body,
        notificationType: notification.notificationType,
        publicationStatus: notification.publicationStatus,
        publishedAt: notification.publishedAt,
      },
    });
  } catch (error) {
    return next(error);
  }
});

module.exports = router;
