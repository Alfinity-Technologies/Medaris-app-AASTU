ALTER TABLE "device_installations"
  ADD COLUMN "profile_name" VARCHAR(200),
  ADD COLUMN "profile_picture_storage_key" TEXT;

CREATE UNIQUE INDEX "device_installations_profile_picture_storage_key_key"
  ON "device_installations"("profile_picture_storage_key");

ALTER TABLE "device_installations"
  ADD CONSTRAINT "device_installations_language_check"
  CHECK ("language_code" IN ('en', 'am'));
