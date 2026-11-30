-- Case-insensitive administrator and pending-request email uniqueness.
CREATE UNIQUE INDEX "admin_users_email_lower_key"
  ON "admin_users" (LOWER("email"));

CREATE UNIQUE INDEX "admin_access_requests_pending_email_key"
  ON "admin_access_requests" (LOWER("email"))
  WHERE "status" = 'PENDING';

-- Only one published/current kitab may exist, and a current kitab must be published.
CREATE UNIQUE INDEX "kitabs_one_current_key"
  ON "kitabs" ((1))
  WHERE "is_current" = true AND "publication_status" = 'PUBLISHED';

ALTER TABLE "kitabs"
  ADD CONSTRAINT "kitabs_current_requires_published"
  CHECK (NOT "is_current" OR "publication_status" = 'PUBLISHED');

-- Kitab file rules: one PDF per kitab, audio tracks are ordered and sized correctly.
CREATE UNIQUE INDEX "material_files_one_pdf_per_kitab_key"
  ON "material_files" ("kitab_id")
  WHERE "file_role" = 'PDF';

ALTER TABLE "material_files"
  ADD CONSTRAINT "material_files_size_nonnegative"
  CHECK ("file_size_bytes" >= 0);

ALTER TABLE "material_files"
  ADD CONSTRAINT "material_files_pdf_rules"
  CHECK (
    ("file_role" = 'PDF' AND "duration_seconds" IS NULL AND "track_number" IS NULL)
    OR
    ("file_role" = 'AUDIO' AND ("track_number" IS NULL OR "track_number" > 0))
  );

ALTER TABLE "material_files"
  ADD CONSTRAINT "material_files_audio_duration"
  CHECK ("duration_seconds" IS NULL OR ("file_role" = 'AUDIO' AND "duration_seconds" > 0));

-- Event and schedule time rules.
ALTER TABLE "events"
  ADD CONSTRAINT "events_end_after_start"
  CHECK ("ends_at" > "starts_at");

ALTER TABLE "events"
  ADD CONSTRAINT "events_poster_metadata_complete"
  CHECK (
    ("poster_file_name" IS NULL AND "poster_mime_type" IS NULL AND "poster_file_size_bytes" IS NULL AND "poster_storage_key" IS NULL)
    OR
    ("poster_file_name" IS NOT NULL AND "poster_mime_type" IS NOT NULL AND "poster_file_size_bytes" IS NOT NULL AND "poster_storage_key" IS NOT NULL)
  );

ALTER TABLE "events"
  ADD CONSTRAINT "events_poster_size_nonnegative"
  CHECK ("poster_file_size_bytes" IS NULL OR "poster_file_size_bytes" >= 0);

ALTER TABLE "qirat_schedules"
  ADD CONSTRAINT "qirat_schedules_end_after_start"
  CHECK ("end_time" > "start_time");

ALTER TABLE "qirat_schedules"
  ADD CONSTRAINT "qirat_schedules_lesson_reference"
  CHECK ("kitab_id" IS NOT NULL OR "lesson_title" IS NOT NULL);

-- Notification source and invitation lifecycle rules.
ALTER TABLE "notifications"
  ADD CONSTRAINT "notifications_one_source"
  CHECK (
    (CASE WHEN "notification_type" = 'ANNOUNCEMENT' THEN 1 ELSE 0 END)
    + (CASE WHEN "notification_type" = 'KITAB' THEN 1 ELSE 0 END)
    + (CASE WHEN "notification_type" = 'EVENT' THEN 1 ELSE 0 END)
    = 1
  );

ALTER TABLE "notifications"
  ADD CONSTRAINT "notifications_source_matches_type"
  CHECK (
    ("notification_type" = 'ANNOUNCEMENT' AND "announcement_id" IS NOT NULL AND "kitab_id" IS NULL AND "event_id" IS NULL)
    OR
    ("notification_type" = 'KITAB' AND "kitab_id" IS NOT NULL AND "announcement_id" IS NULL AND "event_id" IS NULL)
    OR
    ("notification_type" = 'EVENT' AND "event_id" IS NOT NULL AND "announcement_id" IS NULL AND "kitab_id" IS NULL)
  );

ALTER TABLE "admin_access_requests"
  ADD CONSTRAINT "admin_access_requests_review_consistency"
  CHECK (
    ("status" = 'PENDING' AND "reviewed_at" IS NULL AND "reviewed_by_id" IS NULL)
    OR
    ("status" IN ('APPROVED', 'REJECTED') AND "reviewed_at" IS NOT NULL AND "reviewed_by_id" IS NOT NULL)
  );

ALTER TABLE "admin_invitations"
  ADD CONSTRAINT "admin_invitations_expiration_valid"
  CHECK ("expires_at" > "created_at");
