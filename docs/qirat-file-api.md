# Qirat, Learning Material & R2 File API

## Schedule Endpoints

Public:
- `GET /api/qirat-schedules`
- `GET /api/qirat-schedules/upcoming`
- `GET /api/qirat-schedules/previous`
- `GET /api/qirat-schedules/weekly?start=YYYY-MM-DD`
- `GET /api/qirat-schedules/date/YYYY-MM-DD`
- `GET /api/qirat-schedules/:id`

Administrator:
- `POST /api/admin/qirat-schedules`
- `PATCH /api/admin/qirat-schedules/:id`
- `DELETE /api/admin/qirat-schedules/:id`

Create/update body:

```json
{
  "kitabId": "uuid-or-null",
  "lessonTitle": "Tajwid practice",
  "lessonDate": "2026-12-10",
  "startTime": "08:00",
  "endTime": "09:30",
  "location": "Room B-201",
  "status": "SCHEDULED",
  "managingAdminId": "uuid-or-null"
}
```

## Kitab Endpoints

Public:
- `GET /api/kitabs/current`
- `GET /api/kitabs/previous`
- `GET /api/kitabs?page=1&limit=20&category=Qirat`
- `GET /api/kitabs/:id`

Administrator:
- `GET /api/admin/kitabs/admin/all`
- `POST /api/admin/kitabs`
- `PATCH /api/admin/kitabs/:id`
- `DELETE /api/admin/kitabs/:id`

Kitab body:

```json
{
  "title": "Tuhfat al-Atfal",
  "description": "An introductory tajwid text",
  "category": "Tajwid",
  "authorName": "Al-Jamzuri",
  "teacherAdminId": "uuid-or-null",
  "isCurrent": true,
  "publicationStatus": "PUBLISHED"
}
```

## Material File Endpoints

Public:
- `GET /api/material-files/by-kitab/:kitabId`
- `GET /api/material-files/:id/download?view=true|false`
- `GET /api/material-files/:id/url`

Administrator multipart upload:
- `POST /api/admin/material-files/:kitabId/:role`
- `PUT /api/admin/material-files/:id`
- `DELETE /api/admin/material-files/:id`

Valid roles are `PDF` and `AUDIO`.

Multipart fields:
- `file`: required PDF or audio file.
- `publicationStatus`: `DRAFT`, `PUBLISHED`, or `ARCHIVED`.
- `durationSeconds`: optional positive integer for audio.
- `trackNumber`: optional positive integer for audio.

Limits:
- PDF: `application/pdf`, maximum 25 MB.
- Audio: supported audio MIME type, maximum 100 MB.
- Request body size is separate and not the upload limit.

## Cloudflare R2 Configuration

1. In Cloudflare, create an R2 bucket for the application.
2. Create an R2 API token scoped to that bucket with object read and write permissions.
3. Copy the account ID, access key ID, and secret access key into the API's ignored `api/.env` file. Do not commit or share the secret access key.
4. Set these environment variables:

```env
R2_ACCOUNT_ID="your-cloudflare-account-id"
R2_ACCESS_KEY_ID="your-r2-access-key-id"
R2_SECRET_ACCESS_KEY="your-r2-secret-access-key"
R2_BUCKET_NAME="your-r2-bucket-name"
R2_SIGNED_URL_TTL_SECONDS="900"
```

The API uses the private bucket's S3-compatible endpoint. Material and profile-picture downloads use signed URLs; event posters are streamed through `GET /api/events/:id/poster`. `GET /api/health/storage` checks that the bucket is reachable and returns `503` if settings are missing or the R2 check fails. The endpoint does not expose credentials or provider error details.

The API can be started without R2 configured, but file upload and download operations will not work until the settings are present. A successful health check confirms the configured bucket is reachable; it does not verify each individual object's permissions.

Announcement attachments can be uploaded by an administrator as multipart field `file` to `POST /api/admin/announcements/:id/attachments` (maximum 25 MB) and removed with `DELETE /api/admin/announcements/:id/attachments/:attachmentId`. Published attachment URLs are returned as `/api/announcements/attachments/:attachmentId`; draft attachments are not publicly downloadable.

## Security and Integrity

- File uploads require an active administrator access token.
- Raw file bytes are sent directly to R2, not PostgreSQL.
- PostgreSQL stores file names, MIME types, sizes, roles, publication state, and R2 keys.
- PDF records are unique per kitab by database enforcement.
- Replacing a file uploads the new R2 object first, updates PostgreSQL, then removes the old R2 object.
- If database update fails, the new R2 object is removed.
- Deleting a file removes the R2 object before deleting its database record.
- Schedule changes generate global SCHEDULE notifications for anonymous installations.
- Publishing or uploading kitabs creates KITAB notifications.
