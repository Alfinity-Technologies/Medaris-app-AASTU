const prisma = require('../database/client');

function sourceData(notificationType, sourceId) {
  if (notificationType === 'ANNOUNCEMENT') {
    return { announcementId: sourceId };
  }

  if (notificationType === 'KITAB') {
    return { kitabId: sourceId };
  }

  if (notificationType === 'EVENT') {
    return { eventId: sourceId };
  }

  if (notificationType === 'SCHEDULE') {
    return { scheduleId: sourceId };
  }

  throw new Error('Invalid notification source type.');
}

async function createSourceNotification({
  notificationType,
  sourceId,
  title,
  body,
  createdById,
  client = prisma,
}) {
  const source = sourceData(notificationType, sourceId);

  const notification = await client.notification.create({
    data: {
      title,
      body,
      notificationType,
      publicationStatus: 'PUBLISHED',
      publishedAt: new Date(),
      createdById,
      ...source,
    },
  });

  const preferenceField = {
    ANNOUNCEMENT: 'announcementNotificationsEnabled',
    KITAB: 'kitabNotificationsEnabled',
    EVENT: 'eventNotificationsEnabled',
    SCHEDULE: 'eventNotificationsEnabled',
  }[notificationType];

  const enabledDevices = await client.deviceInstallation.findMany({
    where: {
      notificationEnabled: true,
      [preferenceField]: true,
      pushToken: { not: null },
    },
  });

  if (enabledDevices.length > 0) {
    await client.notificationDelivery.createMany({
      data: enabledDevices.map((device) => ({
        notificationId: notification.id,
        deviceInstallationId: device.id,
        deliveryStatus: 'PENDING',
      })),
      skipDuplicates: true,
    });
  }

  return notification;
}

module.exports = { createSourceNotification };
