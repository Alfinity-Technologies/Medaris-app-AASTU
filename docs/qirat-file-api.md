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

Set these environment variables before enabling uploads:

```env
R2_ACCOUNT_ID=""
R2_ACCESS_KEY_ID=""
R2_SECRET_ACCESS_KEY=""
R2_BUCKET_NAME=""
R2_PUBLIC_BASE_URL=""
R2_SIGNED_URL_TTL_SECONDS="900"
```

`R2_PUBLIC_BASE_URL` is reserved for future public delivery. The current implementation uses private S3-compatible objects and signed URLs.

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
