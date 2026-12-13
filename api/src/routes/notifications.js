const express = require('express');
const prisma = require('../database/client');
const requireAdmin = require('../middleware/requireAdmin');
const {
  createInstallationSecret,
  findAuthorizedInstallation,
  hashInstallationSecret,
  hasInstallationSecret,
} = require('../services/deviceInstallationAuth');

const router = express.Router();

function serializeDelivery(delivery) {
  const notification = delivery.notification;
  return {
    id: notification.id,
    title: notification.title,
    body: notification.body,
    notificationType: notification.notificationType,
    publicationStatus: notification.publicationStatus,
    publishedAt: notification.publishedAt,
    createdAt: notification.createdAt,
    delivery: {
      id: delivery.id,
      status: delivery.deliveryStatus,
      sentAt: delivery.sentAt,
      deliveredAt: delivery.deliveredAt,
      readAt: delivery.readAt,
    },
  };
}

router.post('/installations/register', async (req, res, next) => {
  try {
    const installationUuid = String(req.body.installationUuid || '').trim();
    const platform = String(req.body.platform || '').trim().toUpperCase();

    if (!installationUuid || !['ANDROID', 'IOS'].includes(platform)) {
      return res.status(400).json({ success: false, message: 'installationUuid and platform (ANDROID or IOS) are required.' });
    }

    let installation = await prisma.deviceInstallation.findUnique({
      where: { installationUuid },
    });
    let installationSecret;

    if (installation) {
      if (!hasInstallationSecret(installation, req)) {
        return res.status(401).json({ success: false, message: 'Invalid installation credentials.' });
      }

      installation = await prisma.deviceInstallation.update({
        where: { id: installation.id },
        data: {
          platform,
          pushToken: req.body.pushToken ? String(req.body.pushToken).trim() : undefined,
          languageCode: req.body.languageCode ? String(req.body.languageCode).trim().slice(0, 35) : undefined,
          notificationEnabled: req.body.notificationEnabled,
          announcementNotificationsEnabled: req.body.announcementNotificationsEnabled,
          kitabNotificationsEnabled: req.body.kitabNotificationsEnabled,
          eventNotificationsEnabled: req.body.eventNotificationsEnabled,
          lastSeenAt: new Date(),
        },
      });
    } else {
      installationSecret = createInstallationSecret();
      installation = await prisma.deviceInstallation.create({
        data: {
          installationUuid,
          authTokenHash: hashInstallationSecret(installationSecret),
          platform,
          pushToken: req.body.pushToken ? String(req.body.pushToken).trim() : null,
          languageCode: String(req.body.languageCode || 'en').trim().slice(0, 35),
          notificationEnabled: req.body.notificationEnabled !== false,
          announcementNotificationsEnabled: req.body.announcementNotificationsEnabled !== false,
          kitabNotificationsEnabled: req.body.kitabNotificationsEnabled !== false,
          eventNotificationsEnabled: req.body.eventNotificationsEnabled !== false,
          lastSeenAt: new Date(),
        },
      });
    }

    if (installation.notificationEnabled) {
      const notifications = await prisma.notification.findMany({
        where: { publicationStatus: 'PUBLISHED' },
        select: { id: true, notificationType: true },
      });

      const enabledNotificationIds = notifications
        .filter((notification) => {
          if (notification.notificationType === 'ANNOUNCEMENT') return installation.announcementNotificationsEnabled;
          if (notification.notificationType === 'KITAB') return installation.kitabNotificationsEnabled;
          if (notification.notificationType === 'EVENT') return installation.eventNotificationsEnabled;
          return false;
        })
        .map((notification) => notification.id);

      if (enabledNotificationIds.length) {
        await prisma.notificationDelivery.createMany({
          data: enabledNotificationIds.map((notificationId) => ({
            notificationId,
            deviceInstallationId: installation.id,
          })),
          skipDuplicates: true,
        });
      }
    }

    return res.status(200).json({
      success: true,
      data: {
        installationUuid: installation.installationUuid,
        platform: installation.platform,
        languageCode: installation.languageCode,
        notificationEnabled: installation.notificationEnabled,
        ...(installationSecret ? { installationSecret } : {}),
      },
    });
  } catch (error) {
    return next(error);
  }
});

router.get('/', async (req, res, next) => {
  try {
    const resolved = await findAuthorizedInstallation(req);
    if (resolved.error) {
      return res.status(resolved.status).json({ success: false, message: resolved.error });
    }

    const page = Math.max(Number(req.query.page) || 1, 1);
    const limit = Math.min(Math.max(Number(req.query.limit) || 20, 1), 100);

    const where = {
      deviceInstallationId: resolved.installation.id,
      notification: { publicationStatus: 'PUBLISHED' },
    };

    if (req.query.read === 'true') {
      where.readAt = { not: null };
    } else if (req.query.read === 'false') {
      where.readAt = null;
    }

    const [deliveries, total] = await Promise.all([
      prisma.notificationDelivery.findMany({
        where,
        include: { notification: true },
        orderBy: [{ notification: { publishedAt: 'desc' } }, { createdAt: 'desc' }],
        skip: (page - 1) * limit,
        take: limit,
      }),
      prisma.notificationDelivery.count({ where }),
    ]);

    return res.json({
      success: true,
      data: deliveries.map(serializeDelivery),
      pagination: { page, limit, total, totalPages: Math.ceil(total / limit) },
    });
  } catch (error) {
    return next(error);
  }
});

router.get('/unread-count', async (req, res, next) => {
  try {
    const resolved = await findAuthorizedInstallation(req);
    if (resolved.error) {
      return res.status(resolved.status).json({ success: false, message: resolved.error });
    }

    const count = await prisma.notificationDelivery.count({
      where: {
        deviceInstallationId: resolved.installation.id,
        readAt: null,
        notification: { publicationStatus: 'PUBLISHED' },
      },
    });

    return res.json({ success: true, data: { unreadCount: count } });
  } catch (error) {
    return next(error);
  }
});

router.post('/read-all', async (req, res, next) => {
  try {
    const resolved = await findAuthorizedInstallation(req);
    if (resolved.error) {
      return res.status(resolved.status).json({ success: false, message: resolved.error });
    }

    const now = new Date();
    const result = await prisma.notificationDelivery.updateMany({
      where: {
        deviceInstallationId: resolved.installation.id,
        readAt: null,
        notification: { publicationStatus: 'PUBLISHED' },
      },
      data: { readAt: now, deliveryStatus: 'READ' },
    });

    return res.json({ success: true, data: { updatedCount: result.count } });
  } catch (error) {
    return next(error);
  }
});

router.post('/:id/read', async (req, res, next) => {
  try {
    const resolved = await findAuthorizedInstallation(req);
    if (resolved.error) {
      return res.status(resolved.status).json({ success: false, message: resolved.error });
    }

    const now = new Date();
    const delivery = await prisma.notificationDelivery.findUnique({
      where: {
        notificationId_deviceInstallationId: {
          notificationId: req.params.id,
          deviceInstallationId: resolved.installation.id,
        },
      },
      include: { notification: true },
    });

    if (!delivery || delivery.notification.publicationStatus !== 'PUBLISHED') {
      return res.status(404).json({ success: false, message: 'Notification not found.' });
    }

    const updated = await prisma.notificationDelivery.update({
      where: { id: delivery.id },
      data: { readAt: now, deliveryStatus: 'READ' },
      include: { notification: true },
    });

    return res.json({ success: true, data: serializeDelivery(updated) });
  } catch (error) {
    return next(error);
  }
});

router.post('/:id/unread', async (req, res, next) => {
  try {
    const resolved = await findAuthorizedInstallation(req);
    if (resolved.error) {
      return res.status(resolved.status).json({ success: false, message: resolved.error });
    }

    const delivery = await prisma.notificationDelivery.findUnique({
      where: {
        notificationId_deviceInstallationId: {
          notificationId: req.params.id,
          deviceInstallationId: resolved.installation.id,
        },
      },
      include: { notification: true },
    });

    if (!delivery || delivery.notification.publicationStatus !== 'PUBLISHED') {
      return res.status(404).json({ success: false, message: 'Notification not found.' });
    }

    const status = delivery.deliveredAt ? 'DELIVERED' : delivery.sentAt ? 'SENT' : 'PENDING';
    const updated = await prisma.notificationDelivery.update({
      where: { id: delivery.id },
      data: { readAt: null, deliveryStatus: status },
      include: { notification: true },
    });

    return res.json({ success: true, data: serializeDelivery(updated) });
  } catch (error) {
    return next(error);
  }
});

router.get('/:id', async (req, res, next) => {
  try {
    const resolved = await findAuthorizedInstallation(req);
    if (resolved.error) {
      return res.status(resolved.status).json({ success: false, message: resolved.error });
    }

    const delivery = await prisma.notificationDelivery.findUnique({
      where: {
        notificationId_deviceInstallationId: {
          notificationId: req.params.id,
          deviceInstallationId: resolved.installation.id,
        },
      },
      include: { notification: true },
    });

    if (!delivery || delivery.notification.publicationStatus !== 'PUBLISHED') {
      return res.status(404).json({ success: false, message: 'Notification not found.' });
    }

    return res.json({ success: true, data: serializeDelivery(delivery) });
  } catch (error) {
    return next(error);
  }
});

module.exports = router;
