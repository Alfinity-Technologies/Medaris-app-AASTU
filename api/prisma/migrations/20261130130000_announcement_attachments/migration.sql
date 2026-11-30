CREATE TABLE "announcement_attachments" (
    "id" UUID NOT NULL DEFAULT gen_random_uuid(),
    "announcement_id" UUID NOT NULL,
    "file_name" VARCHAR(255) NOT NULL,
    "mime_type" VARCHAR(150) NOT NULL,
    "file_size_bytes" BIGINT NOT NULL,
    "storage_key" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "announcement_attachments_pkey" PRIMARY KEY ("id")
);

ALTER TABLE "announcement_attachments"
  ADD CONSTRAINT "announcement_attachments_file_size_nonnegative"
  CHECK ("file_size_bytes" >= 0);

CREATE UNIQUE INDEX "announcement_attachments_storage_key_key"
  ON "announcement_attachments"("storage_key");

CREATE INDEX "announcement_attachments_announcement_id_idx"
  ON "announcement_attachments"("announcement_id");

ALTER TABLE "announcement_attachments"
  ADD CONSTRAINT "announcement_attachments_announcement_id_fkey"
  FOREIGN KEY ("announcement_id") REFERENCES "announcements"("id")
  ON DELETE CASCADE ON UPDATE CASCADE;
