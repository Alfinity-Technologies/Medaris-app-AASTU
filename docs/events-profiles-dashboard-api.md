# Events, Profiles & Dashboard API

## Role-Based Authorization

The application has one authenticated application role: `ADMIN`. Teachers and Sheikhs use the same administrator account model.

`requireAdmin`:
- Requires a Bearer access token.
- Returns `401` when authentication is missing or invalid.
- Returns `403` when the token role is not `ADMIN` or the account is inactive.
- Loads the current administrator record before allowing mutations.

## Administrator Account

- `POST /api/admin/auth/login` authenticates an administrator and returns an access token.
- `GET /api/admin/auth/me` returns the authenticated administrator's profile.
- `PATCH /api/admin/auth/profile` updates `name` and `email`; password changes also require `currentPassword` and `newPassword` (at least 12 characters).
- Profile image uploads are not supported by the current API.

## Administrator Event Listing

- `GET /api/admin/events/admin/all` returns all event publication states and supports `page`, `limit`, and `status` filters.

## Event Endpoints

Public:
- `GET /api/events`
- `GET /api/events/upcoming`
- `GET /api/events/past`
- `GET /api/events/:id`
- Category filter: `?category=MUHADERA|WELCOME|FAREWELL|GENERAL`

Administrator:
- `POST /api/admin/events`
- `PATCH /api/admin/events/:id`
- `POST /api/admin/events/:id/publish`
- `DELETE /api/admin/events/:id`

Create/update JSON fields:

```json
{
  "title": "Fresh Students Welcome",
  "description": "Welcome program description",
  "location": "Main Campus Hall",
  "category": "Welcome for Fresh Students",
  "startsAt": "2027-01-01T08:00:00Z",
  "endsAt": "2027-01-01T10:00:00Z"
}
```

Valid category names:
- Muhadera
- Welcome for Fresh Students
- Farewell / GC
- Other Events

Poster create/update supports multipart field `poster`. Posters are images up to 10 MB and are stored in Cloudflare R2.

## Anonymous Profile and Preference Endpoints

Profiles belong to anonymous device installations, not student accounts:

- `POST /api/notifications/installations/register` creates an installation and returns a one-time `installationSecret`.
- Send that secret as `Authorization: Bearer <installationSecret>` on profile and notification requests, and on dashboard requests that include an `installationUuid`.
- The secret is stored as a hash and is not returned again. Registration of an existing installation requires the same Bearer secret.
- Keep the secret in protected device storage; do not put it in a URL. If it is lost, create a new installation UUID and register again.
- Installations created before this change have no secret; clients must register with a new UUID.

- `GET /api/profiles?installationUuid=<uuid>`
- `PATCH /api/profiles`
- `PUT /api/profiles/picture`
- `GET /api/profiles/picture?installationUuid=<uuid>`
- `DELETE /api/profiles/picture?installationUuid=<uuid>`

PATCH body:

```json
{
  "installationUuid": "uuid",
  "profileName": "Optional display name",
  "languageCode": "en",
  "preferences": {
    "notificationsEnabled": true,
    "announcements": true,
    "kitabs": true,
    "events": true
  }
}
```

Supported language codes are `en` and `am`.

Profile pictures use multipart field `file`, are images up to 5 MB, and are stored in R2.

## Dashboard Endpoint

- `GET /api/dashboard?installationUuid=<optional uuid>`
- When `installationUuid` is provided, include the installation's Bearer secret as described above. Without an installation UUID, the unread count is `0`.

The response contains:
- `latestAnnouncements`
- `upcomingQiratSessions`
- `upcomingEvents`
- `unreadNotificationCount`
- `currentKitab`
- `relevantLearningMaterials`

The installation UUID is optional. Without it, unread count is `0`.
