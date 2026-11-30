ALTER TABLE "kitabs"
  ADD COLUMN "category" VARCHAR(50) NOT NULL DEFAULT 'General',
  ADD COLUMN "author_name" VARCHAR(200);

ALTER TYPE "notification_type" ADD VALUE 'SCHEDULE';

ALTER TABLE "notifications"
  ADD COLUMN "schedule_id" UUID;

ALTER TABLE "notifications"
  ADD CONSTRAINT "notifications_schedule_id_fkey"
  FOREIGN KEY ("schedule_id") REFERENCES "qirat_schedules"("id")
  ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE "notifications"
  DROP CONSTRAINT IF EXISTS "notifications_one_source";

ALTER TABLE "notifications"
  ADD CONSTRAINT "notifications_one_source"
  CHECK (
    (CASE WHEN "notification_type" = 'ANNOUNCEMENT' THEN 1 ELSE 0 END)
    + (CASE WHEN "notification_type" = 'KITAB' THEN 1 ELSE 0 END)
    + (CASE WHEN "notification_type" = 'EVENT' THEN 1 ELSE 0 END)
    + (CASE WHEN "notification_type" = 'SCHEDULE' THEN 1 ELSE 0 END)
    = 1
  );

ALTER TABLE "notifications"
  DROP CONSTRAINT IF EXISTS "notifications_source_matches_type";

ALTER TABLE "notifications"
  ADD CONSTRAINT "notifications_source_matches_type"
  CHECK (
    ("notification_type" = 'ANNOUNCEMENT' AND "announcement_id" IS NOT NULL AND "kitab_id" IS NULL AND "event_id" IS NULL AND "schedule_id" IS NULL)
    OR
    ("notification_type" = 'KITAB' AND "kitab_id" IS NOT NULL AND "announcement_id" IS NULL AND "event_id" IS NULL AND "schedule_id" IS NULL)
    OR
    ("notification_type" = 'EVENT' AND "event_id" IS NOT NULL AND "announcement_id" IS NULL AND "kitab_id" IS NULL AND "schedule_id" IS NULL)
    OR
    ("notification_type" = 'SCHEDULE' AND "schedule_id" IS NOT NULL AND "announcement_id" IS NULL AND "kitab_id" IS NULL AND "event_id" IS NULL)
  );
