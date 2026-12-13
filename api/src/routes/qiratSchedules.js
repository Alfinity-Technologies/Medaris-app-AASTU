const express = require('express');
const prisma = require('../database/client');
const requireAdmin = require('../middleware/requireAdmin');
const { createSourceNotification } = require('../services/notificationService');

const router = express.Router();

function serializeSchedule(schedule) {
  return {
    id: schedule.id,
    kitabId: schedule.kitabId,
    lessonTitle: schedule.lessonTitle,
    lessonDate: schedule.lessonDate,
    startTime: schedule.startTime,
    endTime: schedule.endTime,
    location: schedule.location,
    status: schedule.status,
    managingAdminId: schedule.managingAdminId,
    createdAt: schedule.createdAt,
    updatedAt: schedule.updatedAt,
  };
}

function parseTime(value) {
  if (typeof value !== 'string') return null;
  const match = value.match(/^([01]\d|2[0-3]):([0-5]\d)(?::([0-5]\d))?$/);
  if (!match) return null;
  return `${match[1]}:${match[2]}:${match[3] || '00'}`;
}

function validateSchedule(body) {
  const lessonDate = String(body.lessonDate || '').trim();
  const startTime = parseTime(body.startTime);
  const endTime = parseTime(body.endTime);
  const location = String(body.location || '').trim();

  if (!/^\d{4}-\d{2}-\d{2}$/.test(lessonDate)) {
    return { error: 'lessonDate must use YYYY-MM-DD.' };
  }

  const date = new Date(`${lessonDate}T00:00:00Z`);
  if (Number.isNaN(date.getTime()) || date.toISOString().slice(0, 10) !== lessonDate) {
    return { error: 'lessonDate is not a valid calendar date.' };
  }

  if (!startTime || !endTime) {
    return { error: 'startTime and endTime must use HH:mm or HH:mm:ss.' };
  }

  if (endTime <= startTime) {
    return { error: 'endTime must be later than startTime.' };
  }

  if (!location) {
    return { error: 'location is required.' };
  }

  return {
    data: {
      lessonDate: date,
      startTime: new Date(`1970-01-01T${startTime}Z`),
      endTime: new Date(`1970-01-01T${endTime}Z`),
      location,
      lessonTitle: body.lessonTitle ? String(body.lessonTitle).trim() : null,
      kitabId: body.kitabId ? String(body.kitabId).trim() : null,
      status: ['SCHEDULED', 'CANCELLED', 'COMPLETED'].includes(body.status)
        ? body.status
        : 'SCHEDULED',
      managingAdminId: body.managingAdminId ? String(body.managingAdminId).trim() : null,
    },
  };
}

router.get('/', async (req, res, next) => {
  try {
    const page = Math.max(Number(req.query.page) || 1, 1);
    const limit = Math.min(Math.max(Number(req.query.limit) || 20, 1), 100);
    const status = String(req.query.status || '').trim().toUpperCase();

    const where = {};
    if (['SCHEDULED', 'CANCELLED', 'COMPLETED'].includes(status)) {
      where.status = status;
    }

    const [sessions, total] = await Promise.all([
      prisma.qiratSchedule.findMany({
        where,
        include: { kitab: true, managingAdmin: true },
        orderBy: [{ lessonDate: 'asc' }, { startTime: 'asc' }],
        skip: (page - 1) * limit,
        take: limit,
      }),
      prisma.qiratSchedule.count({ where }),
    ]);

    return res.json({
      success: true,
      data: sessions.map(serializeSchedule),
      pagination: { page, limit, total, totalPages: Math.ceil(total / limit) },
    });
  } catch (error) {
    return next(error);
  }
});

router.get('/upcoming', async (req, res, next) => {
  try {
    const today = new Date().toISOString().slice(0, 10);
    const sessions = await prisma.qiratSchedule.findMany({
      where: { lessonDate: { gte: new Date(`${today}T00:00:00Z`) }, status: 'SCHEDULED' },
      orderBy: [{ lessonDate: 'asc' }, { startTime: 'asc' }],
    });
    return res.json({ success: true, data: sessions.map(serializeSchedule) });
  } catch (error) {
    return next(error);
  }
});

router.get('/previous', async (req, res, next) => {
  try {
    const today = new Date().toISOString().slice(0, 10);
    const sessions = await prisma.qiratSchedule.findMany({
      where: { lessonDate: { lt: new Date(`${today}T00:00:00Z`) } },
      orderBy: [{ lessonDate: 'desc' }, { startTime: 'desc' }],
    });
    return res.json({ success: true, data: sessions.map(serializeSchedule) });
  } catch (error) {
    return next(error);
  }
});

router.get('/weekly', async (req, res, next) => {
  try {
    const start = req.query.start ? String(req.query.start) : new Date().toISOString().slice(0, 10);
    const startDate = new Date(`${start}T00:00:00Z`);

    if (Number.isNaN(startDate.getTime())) {
      return res.status(400).json({ success: false, message: 'start must use YYYY-MM-DD.' });
    }

    const endDate = new Date(startDate);
    endDate.setUTCDate(endDate.getUTCDate() + 6);

    const sessions = await prisma.qiratSchedule.findMany({
      where: {
        lessonDate: {
          gte: new Date(`${start}T00:00:00Z`),
          lte: new Date(`${endDate.toISOString().slice(0, 10)}T00:00:00Z`),
        },
      },
      orderBy: [{ lessonDate: 'asc' }, { startTime: 'asc' }],
    });

    return res.json({ success: true, data: sessions.map(serializeSchedule) });
  } catch (error) {
    return next(error);
  }
});

router.get('/date/:date', async (req, res, next) => {
  try {
    const date = req.params.date;
    if (!/^\d{4}-\d{2}-\d{2}$/.test(date)) {
      return res.status(400).json({ success: false, message: 'Date must use YYYY-MM-DD.' });
    }

    const sessions = await prisma.qiratSchedule.findMany({
      where: { lessonDate: new Date(`${date}T00:00:00Z`) },
      orderBy: [{ startTime: 'asc' }],
    });

    return res.json({ success: true, data: sessions.map(serializeSchedule) });
  } catch (error) {
    return next(error);
  }
});

router.get('/:id', async (req, res, next) => {
  try {
    const session = await prisma.qiratSchedule.findUnique({
      where: { id: req.params.id },
      include: { kitab: true, managingAdmin: true },
    });

    if (!session) {
      return res.status(404).json({ success: false, message: 'Qirat session not found.' });
    }

    return res.json({ success: true, data: serializeSchedule(session) });
  } catch (error) {
    return next(error);
  }
});

router.post('/', requireAdmin, async (req, res, next) => {
  try {
    const validated = validateSchedule(req.body);
    if (validated.error) return res.status(400).json({ success: false, message: validated.error });

    const session = await prisma.$transaction(async (tx) => {
      const created = await tx.qiratSchedule.create({
        data: {
          ...validated.data,
          managingAdminId: validated.data.managingAdminId || req.admin.id,
        },
      });

      await createSourceNotification({
        client: tx,
        notificationType: 'SCHEDULE',
        sourceId: created.id,
        title: 'New or updated Qirat session',
        body: `${created.lessonTitle || 'Qirat session'} is scheduled for ${created.lessonDate} at ${created.startTime}.`,
        createdById: req.admin.id,
      });

      return created;
    });

    return res.status(201).json({ success: true, data: serializeSchedule(session) });
  } catch (error) {
    return next(error);
  }
});

router.patch('/:id', requireAdmin, async (req, res, next) => {
  try {
    const existing = await prisma.qiratSchedule.findUnique({ where: { id: req.params.id } });
    if (!existing) return res.status(404).json({ success: false, message: 'Qirat session not found.' });

    const merged = {
      lessonDate: req.body.lessonDate ?? existing.lessonDate,
      startTime: req.body.startTime ?? existing.startTime,
      endTime: req.body.endTime ?? existing.endTime,
      location: req.body.location ?? existing.location,
      lessonTitle: req.body.lessonTitle ?? existing.lessonTitle,
      kitabId: req.body.kitabId ?? existing.kitabId,
      status: req.body.status ?? existing.status,
      managingAdminId: req.body.managingAdminId ?? existing.managingAdminId,
    };

    const startTime = typeof merged.startTime === 'string'
      ? merged.startTime.slice(0, 8)
      : merged.startTime instanceof Date
        ? merged.startTime.toISOString().slice(11, 19)
        : existing.startTime.toISOString().slice(11, 19);
    const endTime = typeof merged.endTime === 'string'
      ? merged.endTime.slice(0, 8)
      : merged.endTime instanceof Date
        ? merged.endTime.toISOString().slice(11, 19)
        : existing.endTime.toISOString().slice(11, 19);
    const lessonDate = merged.lessonDate instanceof Date
      ? merged.lessonDate.toISOString().slice(0, 10)
      : String(merged.lessonDate).slice(0, 10);

    const validated = validateSchedule({
      ...merged,
      lessonDate,
      startTime,
      endTime,
    });
    if (validated.error) return res.status(400).json({ success: false, message: validated.error });

    const session = await prisma.$transaction(async (tx) => {
      const updated = await tx.qiratSchedule.update({
        where: { id: existing.id },
        data: validated.data,
      });

      await createSourceNotification({
        client: tx,
        notificationType: 'SCHEDULE',
        sourceId: updated.id,
        title: 'Qirat session updated',
        body: `${updated.lessonTitle || 'Qirat session'} changed to ${updated.lessonDate} at ${updated.startTime}.`,
        createdById: req.admin.id,
      });

      return updated;
    });

    return res.json({ success: true, data: serializeSchedule(session) });
  } catch (error) {
    return next(error);
  }
});

router.delete('/:id', requireAdmin, async (req, res, next) => {
  try {
    await prisma.$transaction(async (tx) => {
      await tx.notification.deleteMany({ where: { scheduleId: req.params.id } });
      await tx.qiratSchedule.delete({ where: { id: req.params.id } });
    });
    return res.json({ success: true, message: 'Qirat session deleted.' });
  } catch (error) {
    if (error.code === 'P2025') {
      return res.status(404).json({ success: false, message: 'Qirat session not found.' });
    }
    return next(error);
  }
});

module.exports = router;
