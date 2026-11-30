# Campus Medresa Database Design

## 1. Scope

This design implements the approved Campus Medresa MVP database foundation. It does not add authenticated student accounts or separate teacher/admin entities.

## 2. Requirements Breakdown

### Confirmed

- Anonymous mobile users retrieve published announcements, kitabs, files, schedules, events, and notifications.
- Administrators are authenticated users represented by `admin_users`.
- Teachers and Sheikhs are administrators.
- Access requests are submitted publicly and reviewed only by active administrators.
- Invitations are hashed, expiring, and single-use.
- Historical content remains valid after administrator deactivation.
- Only one published/current kitab exists at a time.
- Kitabs can contain one PDF and multiple audio tracks.
- Events support optional poster metadata.
- Schedules and events use campus-local date/time semantics with explicitly stored UTC timestamps for events.
- Mobile installations support push delivery and notification preferences.

### Architectural Decisions

- PostgreSQL is the target database.
- UUIDs are externally visible primary keys.
- PostgreSQL `TIMESTAMPTZ` stores absolute timestamps.
- Administrative and content timestamps are UTC-backed by PostgreSQL.
- The campus display timezone is `Africa/Addis_Ababa`.
- Files are stored by object-storage key, not binary content in the database.

### Proposed

- Notification delivery and read state are per installation.
- Revocable refresh sessions support secure administrator authentication.
- Audit logs retain administrative actions.
- A soft-deactivation model replaces destructive administrator deletion.

### Unresolved

- Final API payload names and endpoint contracts.
- Whether every published kitab requires a PDF.
- Whether track numbers and durations are mandatory metadata.
- Whether rejected access requests may be resubmitted.
- Push notification provider choice.

## 3. Entities

| Table                     | Purpose                                                               |
| ------------------------- | --------------------------------------------------------------------- |
| `admin_users`             | Authenticated administrator accounts; includes teachers and Sheikhs.  |
| `admin_access_requests`   | Public requests for dashboard access.                                 |
| `admin_invitations`       | Hashed, expiring, single-use invitations issued after approval.       |
| `admin_refresh_sessions`  | Revocable administrator refresh credentials and session metadata.     |
| `kitabs`                  | Current and previous Qirat kitabs.                                    |
| `material_files`          | PDF and audio metadata for kitabs.                                    |
| `announcements`           | Publication-managed campus announcements.                             |
| `events`                  | Muhadera, welcome, farewell/GC, and general campus events.            |
| `qirat_schedules`         | Scheduled lessons and their campus location/status.                   |
| `notifications`           | Global notification content and publication state.                    |
| `notification_deliveries` | Per-installation send, delivery, and read state.                      |
| `device_installations`    | Anonymous mobile installation, push token, language, and preferences. |
| `audit_logs`              | Immutable administrative action history.                              |

No student account table is included.

## 4. Relationships

- One `admin_users` row creates many announcements, kitabs, events, schedules, notifications, and audit records.
- One active administrator may review many access requests.
- One approved access request has exactly one invitation.
- One administrator may have many refresh sessions.
- One kitab is authored or taught by zero or one administrator and uploaded under one administrator record.
- One kitab has many material files.
- One material file belongs to exactly one kitab.
- One event is created by one administrator and has optional poster metadata.
- One schedule has zero or one associated kitab and is managed by zero or one administrator.
- One notification may generate many notification-delivery records.
- One device installation has many notification-delivery records.
- One administrator may be the approver for many access requests.
- Audit actor is retained for historical records.

There are no many-to-many tables in the MVP.

## 5. Normalization

### 1NF

- No repeating file, audio, or notification collections are stored in scalar fields.
- Language and platform values are scalar enum-like values.
- File metadata is stored in one row per file.

### 2NF

- File metadata depends only on `material_files.id`, not on kitab information.
- Delivery status depends on `notification_deliveries.id`, with notification and installation IDs as foreign keys.

### 3NF

- Administrator identity and email are not duplicated in content tables; content references `admin_users.id`.
- Notification read state is separate from notification publication state.
- Kitab metadata is separate from its file metadata.
- Invitation metadata references the approved access request instead of copying applicant details.

## 6. Integrity Rules

- Administrator email uniqueness is enforced case-insensitively.
- Password and invitation token fields store only hashes.
- Access requests remain pending until explicitly approved or rejected by an active administrator.
- A partial unique index permits at most one active pending request per normalized email.
- Each approved request can generate at most one invitation.
- An invitation can be used once and only before expiration.
- A partial unique index permits at most one published/current kitab.
- A publication status/check constraint prevents a non-published kitab from being marked current.
- Schedules reject end times not later than start times.
- Events reject end times not later than start times.
- Material files reject the wrong role/file combination.
- At most one PDF row is allowed per kitab.
- Device installation identifiers and push tokens are unique where present.

## 7. Current Kitab Transaction

Changing the current kitab must execute in one transaction:

1. Update the old current kitab to `is_current = false`.
2. Update the new kitab to `is_current = true` and `publication_status = 'published'`.
3. Commit only if both updates succeed.

The partial unique index is a database safeguard against concurrent or accidental double-current state.

## 8. Anonymous Notification Model

`notifications` represents content published once. `device_installations` represents a physical app installation, identified by a stable installation UUID. `notification_deliveries` records send and read state per installation.

This allows the system to answer “was this notification read on this installation?” but does not create a student identity or promise synchronized history across different installations.

## 9. Deletion Policy

- Administrators use soft deactivation through `is_active`; they are not deleted.
- Access requests and invitations remain for audit/history.
- Kitabs, announcements, events, schedules, and notifications are archived rather than hard-deleted.
- Device installations and old delivery records may be purged according to a future retention policy.
- Audit logs are append-only in application behavior and are not deleted as part of normal operations.
