const express = require('express');
const prisma = require('../database/client');
const { findAuthorizedInstallation } = require('../services/deviceInstallationAuth');

const router = express.Router();

function jsonSafe(value) {
  return JSON.parse(JSON.stringify(value, (key, item) =>
    typeof item === 'bigint' ? Number(item) : item,
  ));
}

router.get('/', async (req, res, next) => {
  try {
    const installationUuid = String(req.query.installationUuid || '').trim();

    let installation = null;
    if (installationUuid) {
      const result = await findAuthorizedInstallation(req);
      if (result.error) {
        return res.status(result.status).json({ success: false, message: result.error });
      }
      installation = result.installation;
    }

    const [announcements, sessions, events, currentKitab, previousKitabs] = await Promise.all([
      prisma.announcement.findMany({
        where: { publicationStatus: 'PUBLISHED' },
        include: {
          attachments: true,
          createdBy: { select: { id: true, name: true } },
        },
        orderBy: [{ publishedAt: 'desc' }],
        take: 5,
      }),
      prisma.qiratSchedule.findMany({
        where: { lessonDate: { gte: new Date(new Date().toISOString().slice(0, 10) + 'T00:00:00Z') }, status: 'SCHEDULED' },
        orderBy: [{ lessonDate: 'asc' }, { startTime: 'asc' }],
        take: 5,
      }),
      prisma.event.findMany({
        where: { publicationStatus: 'PUBLISHED', endsAt: { gte: new Date() } },
        orderBy: [{ startsAt: 'asc' }],
        take: 5,
      }),
      prisma.kitab.findFirst({
        where: { isCurrent: true, publicationStatus: 'PUBLISHED' },
        include: {
          materialFiles: true,
          teacher: { select: { id: true, name: true } },
        },
      }),
      prisma.kitab.findMany({
        where: { isCurrent: false, publicationStatus: 'PUBLISHED' },
        include: {
          materialFiles: true,
          teacher: { select: { id: true, name: true } },
        },
        orderBy: [{ publishedAt: 'desc' }],
        take: 5,
      }),
    ]);

    const recentEvents = events.length
      ? []
      : await prisma.event.findMany({
          where: { publicationStatus: 'PUBLISHED' },
          orderBy: [{ startsAt: 'desc' }],
          take: 3,
        });

    let unreadNotificationCount = 0;

    if (installation) {
      unreadNotificationCount = await prisma.notificationDelivery.count({
        where: {
          deviceInstallationId: installation.id,
          readAt: null,
          notification: { publicationStatus: 'PUBLISHED' },
        },
      });
    }

    return res.json({
      success: true,
      data: {
        latestAnnouncements: jsonSafe(announcements),
        upcomingQiratSessions: jsonSafe(sessions),
        upcomingEvents: jsonSafe(events),
        recentEvents: jsonSafe(recentEvents),
        unreadNotificationCount,
        currentKitab: jsonSafe(currentKitab),
        relevantLearningMaterials: jsonSafe(previousKitabs),
      },
    });
  } catch (error) {
    return next(error);
  }
});

module.exports = router;
