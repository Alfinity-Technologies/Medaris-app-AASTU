# Campus Medresa Data Dictionary

All primary and foreign keys use UUID values unless explicitly noted. PostgreSQL type names are used.

## admin_users

| Column          | Type         | Constraints                                   | Description                                     |
| --------------- | ------------ | --------------------------------------------- | ----------------------------------------------- |
| `id`            | UUID         | PRIMARY KEY                                   | Administrator identifier.                       |
| `name`          | VARCHAR(200) | NOT NULL                                      | Administrator display name.                     |
| `email`         | VARCHAR(320) | NOT NULL, UNIQUE, case-insensitive uniqueness | Login email.                                    |
| `password_hash` | TEXT         | NOT NULL                                      | Secure password hash only.                      |
| `is_active`     | BOOLEAN      | NOT NULL, DEFAULT TRUE                        | Controls dashboard access and request approval. |
| `last_login_at` | TIMESTAMPTZ  | NULL                                          | Last successful authentication.                 |
| `created_at`    | TIMESTAMPTZ  | NOT NULL, DEFAULT NOW()                       | Account creation time.                          |
| `updated_at`    | TIMESTAMPTZ  | NOT NULL, DEFAULT NOW()                       | Last account update.                            |

## admin_access_requests

| Column           | Type         | Constraints                               | Description                                    |
| ---------------- | ------------ | ----------------------------------------- | ---------------------------------------------- |
| `id`             | UUID         | PRIMARY KEY                               | Request identifier.                            |
| `name`           | VARCHAR(200) | NOT NULL                                  | Applicant name.                                |
| `email`          | VARCHAR(320) | NOT NULL                                  | Applicant email.                               |
| `reason`         | TEXT         | NOT NULL                                  | Reason for requesting access.                  |
| `status`         | VARCHAR(20)  | NOT NULL, CHECK pending/approved/rejected | Review state.                                  |
| `requested_at`   | TIMESTAMPTZ  | NOT NULL, DEFAULT NOW()                   | Submission time.                               |
| `reviewed_at`    | TIMESTAMPTZ  | NULL                                      | Approval/rejection time.                       |
| `reviewed_by_id` | UUID         | NULL, FK admin_users(id)                  | Active administrator who reviewed the request. |
| `review_notes`   | TEXT         | NULL                                      | Optional review note.                          |

Index: partial unique index on lower(email) where status = 'pending'.

## admin_invitations

| Column              | Type        | Constraints                      | Description                                  |
| ------------------- | ----------- | -------------------------------- | -------------------------------------------- |
| `id`                | UUID        | PRIMARY KEY                      | Invitation identifier.                       |
| `access_request_id` | UUID        | NOT NULL, UNIQUE, FK             | Approved request this invitation belongs to. |
| `created_by_id`     | UUID        | NOT NULL, FK admin_users(id)     | Approving administrator.                     |
| `token_hash`        | VARCHAR(64) | NOT NULL, UNIQUE                 | Hash of the one-time invitation token.       |
| `expires_at`        | TIMESTAMPTZ | NOT NULL                         | Expiration time.                             |
| `accepted_at`       | TIMESTAMPTZ | NULL                             | Successful acceptance time.                  |
| `revoked_at`        | TIMESTAMPTZ | NULL                             | Administrative revocation time.              |
| `accepted_admin_id` | UUID        | NULL, UNIQUE, FK admin_users(id) | Administrator created by this invitation.    |
| `created_at`        | TIMESTAMPTZ | NOT NULL, DEFAULT NOW()          | Invitation creation time.                    |

A row is reusable neither after acceptance nor after expiration/revocation.

## admin_refresh_sessions

| Column       | Type        | Constraints                                     | Description                  |
| ------------ | ----------- | ----------------------------------------------- | ---------------------------- |
| `id`         | UUID        | PRIMARY KEY                                     | Session identifier.          |
| `admin_id`   | UUID        | NOT NULL, FK admin_users(id), ON DELETE CASCADE | Owning administrator.        |
| `token_hash` | VARCHAR(64) | NOT NULL, UNIQUE                                | Hash of refresh token.       |
| `expires_at` | TIMESTAMPTZ | NOT NULL                                        | Session expiration.          |
| `revoked_at` | TIMESTAMPTZ | NULL                                            | Session revocation time.     |
| `created_at` | TIMESTAMPTZ | NOT NULL, DEFAULT NOW()                         | Session creation time.       |
| `ip_address` | VARCHAR(45) | NULL                                            | Optional IPv4/IPv6 record.   |
| `user_agent` | TEXT        | NULL                                            | Optional client description. |

## kitabs

| Column               | Type         | Constraints                              | Description                                      |
| -------------------- | ------------ | ---------------------------------------- | ------------------------------------------------ |
| `id`                 | UUID         | PRIMARY KEY                              | Kitab identifier.                                |
| `title`              | VARCHAR(300) | NOT NULL                                 | Kitab title.                                     |
| `description`        | TEXT         | NULL                                     | Kitab description.                               |
| `teacher_admin_id`   | UUID         | NULL, FK admin_users(id)                 | Teacher/administrator associated with the kitab. |
| `uploading_admin_id` | UUID         | NOT NULL, FK admin_users(id)             | Administrator who uploaded it.                   |
| `is_current`         | BOOLEAN      | NOT NULL, DEFAULT FALSE                  | Whether this is the current kitab.               |
| `publication_status` | VARCHAR(20)  | NOT NULL, CHECK draft/published/archived | Publication state.                               |
| `published_at`       | TIMESTAMPTZ  | NULL                                     | Publication time.                                |
| `created_at`         | TIMESTAMPTZ  | NOT NULL, DEFAULT NOW()                  | Creation time.                                   |
| `updated_at`         | TIMESTAMPTZ  | NOT NULL, DEFAULT NOW()                  | Update time.                                     |

Partial unique index: one row where `is_current = TRUE AND publication_status = 'published'`. Check constraint: `NOT is_current OR publication_status = 'published'`.

## material_files

| Column               | Type         | Constraints                                 | Description                    |
| -------------------- | ------------ | ------------------------------------------- | ------------------------------ |
| `id`                 | UUID         | PRIMARY KEY                                 | File record identifier.        |
| `kitab_id`           | UUID         | NOT NULL, FK kitabs(id), ON DELETE RESTRICT | Owning kitab.                  |
| `uploading_admin_id` | UUID         | NOT NULL, FK admin_users(id)                | Administrator who uploaded it. |
| `file_name`          | VARCHAR(255) | NOT NULL                                    | Original/display file name.    |
| `file_role`          | VARCHAR(20)  | NOT NULL, CHECK pdf/audio                   | File category.                 |
| `mime_type`          | VARCHAR(150) | NOT NULL                                    | MIME type.                     |
| `file_size_bytes`    | BIGINT       | NOT NULL, CHECK >= 0                        | File size.                     |
| `storage_key`        | TEXT         | NOT NULL, UNIQUE                            | Object-storage key.            |
| `duration_seconds`   | INTEGER      | NULL, CHECK > 0 for audio                   | Audio duration.                |
| `is_available`       | BOOLEAN      | NOT NULL, DEFAULT TRUE                      | Storage availability state.    |
| `publication_status` | VARCHAR(20)  | NOT NULL, CHECK draft/published/archived    | Publication state.             |
| `track_number`       | INTEGER      | NULL, CHECK > 0                             | Optional audio ordering.       |
| `created_at`         | TIMESTAMPTZ  | NOT NULL, DEFAULT NOW()                     | Upload record creation.        |
| `updated_at`         | TIMESTAMPTZ  | NOT NULL, DEFAULT NOW()                     | Update time.                   |

Indexes: `(kitab_id, publication_status)`, `(kitab_id, file_role, track_number)`. Partial unique index allows at most one PDF row per kitab. Check constraint: PDF cannot have duration; audio may have duration. Track number should apply only to audio.

## announcements

| Column               | Type         | Constraints                              | Description                         |
| -------------------- | ------------ | ---------------------------------------- | ----------------------------------- |
| `id`                 | UUID         | PRIMARY KEY                              | Announcement identifier.            |
| `title`              | VARCHAR(300) | NOT NULL                                 | Title.                              |
| `body`               | TEXT         | NOT NULL                                 | Announcement content.               |
| `category`           | VARCHAR(50)  | NOT NULL                                 | Announcement category.              |
| `publication_status` | VARCHAR(20)  | NOT NULL, CHECK draft/published/archived | Publication state.                  |
| `published_at`       | TIMESTAMPTZ  | NULL                                     | Publication time.                   |
| `created_by_id`      | UUID         | NOT NULL, FK admin_users(id)             | Creating administrator.             |
| `updated_by_id`      | UUID         | NULL, FK admin_users(id)                 | Most recent updating administrator. |
| `created_at`         | TIMESTAMPTZ  | NOT NULL, DEFAULT NOW()                  | Creation time.                      |
| `updated_at`         | TIMESTAMPTZ  | NOT NULL, DEFAULT NOW()                  | Update time.                        |

Index: `(publication_status, published_at DESC)`.

## events

| Column                   | Type         | Constraints                                       | Description                |
| ------------------------ | ------------ | ------------------------------------------------- | -------------------------- |
| `id`                     | UUID         | PRIMARY KEY                                       | Event identifier.          |
| `title`                  | VARCHAR(300) | NOT NULL                                          | Event title.               |
| `description`            | TEXT         | NOT NULL                                          | Event description.         |
| `event_type`             | VARCHAR(30)  | NOT NULL, CHECK muhadera/welcome/farewell/general | Event category.            |
| `starts_at`              | TIMESTAMPTZ  | NOT NULL                                          | Absolute start instant.    |
| `ends_at`                | TIMESTAMPTZ  | NOT NULL                                          | Absolute end instant.      |
| `location`               | VARCHAR(300) | NOT NULL                                          | Campus/location text.      |
| `publication_status`     | VARCHAR(20)  | NOT NULL, CHECK draft/published/archived          | Publication state.         |
| `published_at`           | TIMESTAMPTZ  | NULL                                              | Publication time.          |
| `poster_file_name`       | VARCHAR(255) | NULL                                              | Poster display name.       |
| `poster_mime_type`       | VARCHAR(150) | NULL                                              | Poster MIME type.          |
| `poster_file_size_bytes` | BIGINT       | NULL, CHECK >= 0                                  | Poster size.               |
| `poster_storage_key`     | TEXT         | NULL, UNIQUE                                      | Poster object-storage key. |
| `created_by_id`          | UUID         | NOT NULL, FK admin_users(id)                      | Creating administrator.    |
| `created_at`             | TIMESTAMPTZ  | NOT NULL, DEFAULT NOW()                           | Creation time.             |
| `updated_at`             | TIMESTAMPTZ  | NOT NULL, DEFAULT NOW()                           | Update time.               |

Check: `ends_at > starts_at`. Poster metadata fields must be all present or all absent.

## qirat_schedules

| Column              | Type                   | Constraints                                   | Description                    |
| ------------------- | ---------------------- | --------------------------------------------- | ------------------------------ |
| `id`                | UUID                   | PRIMARY KEY                                   | Schedule row identifier.       |
| `kitab_id`          | UUID                   | NULL, FK kitabs(id)                           | Optional associated kitab.     |
| `lesson_title`      | VARCHAR(300)           | NULL                                          | Direct lesson/title text.      |
| `lesson_date`       | DATE                   | NOT NULL                                      | Campus calendar date.          |
| `start_time`        | TIME WITHOUT TIME ZONE | NOT NULL                                      | Campus-local start clock time. |
| `end_time`          | TIME WITHOUT TIME ZONE | NOT NULL                                      | Campus-local end clock time.   |
| `location`          | VARCHAR(300)           | NOT NULL                                      | Classroom or campus location.  |
| `status`            | VARCHAR(20)            | NOT NULL, CHECK scheduled/cancelled/completed | Schedule state.                |
| `managing_admin_id` | UUID                   | NULL, FK admin_users(id)                      | Responsible administrator.     |
| `created_at`        | TIMESTAMPTZ            | NOT NULL, DEFAULT NOW()                       | Creation time.                 |
| `updated_at`        | TIMESTAMPTZ            | NOT NULL, DEFAULT NOW()                       | Update time.                   |

Check: `end_time > start_time`. Check: kitab_id or lesson_title must be present. Index: `(lesson_date, start_time)`.

## notifications

| Column               | Type         | Constraints                              | Description                     |
| -------------------- | ------------ | ---------------------------------------- | ------------------------------- |
| `id`                 | UUID         | PRIMARY KEY                              | Global notification identifier. |
| `title`              | VARCHAR(300) | NOT NULL                                 | Notification title.             |
| `body`               | TEXT         | NOT NULL                                 | Notification body.              |
| `notification_type`  | VARCHAR(30)  | NOT NULL, CHECK announcement/kitab/event | Source category.                |
| `publication_status` | VARCHAR(20)  | NOT NULL, CHECK draft/published/archived | Publication state.              |
| `published_at`       | TIMESTAMPTZ  | NULL                                     | Publication time.               |
| `announcement_id`    | UUID         | NULL, FK announcements(id)               | Source announcement.            |
| `kitab_id`           | UUID         | NULL, FK kitabs(id)                      | Source kitab.                   |
| `event_id`           | UUID         | NULL, FK events(id)                      | Source event.                   |
| `created_by_id`      | UUID         | NOT NULL, FK admin_users(id)             | Publishing administrator.       |
| `created_at`         | TIMESTAMPTZ  | NOT NULL, DEFAULT NOW()                  | Creation time.                  |

Exactly one source FK should be populated and match `notification_type`; validate in service and check constraints where practical.

## notification_deliveries

| Column                   | Type        | Constraints                                              | Description                    |
| ------------------------ | ----------- | -------------------------------------------------------- | ------------------------------ |
| `id`                     | UUID        | PRIMARY KEY                                              | Delivery record identifier.    |
| `notification_id`        | UUID        | NOT NULL, FK notifications(id), ON DELETE CASCADE        | Notification sent.             |
| `device_installation_id` | UUID        | NOT NULL, FK device_installations(id), ON DELETE CASCADE | Receiving installation.        |
| `sent_at`                | TIMESTAMPTZ | NULL                                                     | Push send time.                |
| `delivered_at`           | TIMESTAMPTZ | NULL                                                     | Provider/device delivery time. |
| `read_at`                | TIMESTAMPTZ | NULL                                                     | Read time on installation.     |
| `delivery_status`        | VARCHAR(20) | NOT NULL, CHECK pending/sent/delivered/read/failed       | Current delivery state.        |
| `failure_reason`         | TEXT        | NULL                                                     | Provider failure detail.       |
| `created_at`             | TIMESTAMPTZ | NOT NULL, DEFAULT NOW()                                  | Record creation.               |
| `updated_at`             | TIMESTAMPTZ | NOT NULL, DEFAULT NOW()                                  | Record update.                 |

Unique `(notification_id, device_installation_id)` prevents duplicate delivery rows.

## device_installations

| Column                               | Type         | Constraints                 | Description                                   |
| ------------------------------------ | ------------ | --------------------------- | --------------------------------------------- |
| `id`                                 | UUID         | PRIMARY KEY                 | Internal installation identifier.             |
| `installation_uuid`                  | UUID         | NOT NULL, UNIQUE            | Stable anonymous app-installation identifier. |
| `push_token`                         | VARCHAR(500) | NULL, UNIQUE                | Platform push token.                          |
| `platform`                           | VARCHAR(20)  | NOT NULL, CHECK android/ios | Mobile platform.                              |
| `language_code`                      | VARCHAR(35)  | NOT NULL, DEFAULT 'en'      | Preferred app language.                       |
| `notification_enabled`               | BOOLEAN      | NOT NULL, DEFAULT TRUE      | Master notification preference.               |
| `announcement_notifications_enabled` | BOOLEAN      | NOT NULL, DEFAULT TRUE      | Announcement preference.                      |
| `kitab_notifications_enabled`        | BOOLEAN      | NOT NULL, DEFAULT TRUE      | Kitab preference.                             |
| `event_notifications_enabled`        | BOOLEAN      | NOT NULL, DEFAULT TRUE      | Event preference.                             |
| `last_seen_at`                       | TIMESTAMPTZ  | NULL                        | Last activity timestamp.                      |
| `created_at`                         | TIMESTAMPTZ  | NOT NULL, DEFAULT NOW()     | Registration time.                            |
| `updated_at`                         | TIMESTAMPTZ  | NOT NULL, DEFAULT NOW()     | Update time.                                  |

## audit_logs

| Column           | Type         | Constraints                                  | Description                 |
| ---------------- | ------------ | -------------------------------------------- | --------------------------- |
| `id`             | UUID         | PRIMARY KEY                                  | Audit record identifier.    |
| `actor_admin_id` | UUID         | NULL, FK admin_users(id), ON DELETE RESTRICT | Acting administrator.       |
| `action`         | VARCHAR(100) | NOT NULL                                     | Action name.                |
| `entity_type`    | VARCHAR(100) | NOT NULL                                     | Affected entity type.       |
| `entity_id`      | UUID         | NULL                                         | Affected entity identifier. |
| `metadata`       | JSONB        | NOT NULL, DEFAULT '{}'                       | Structured action details.  |
| `ip_address`     | VARCHAR(45)  | NULL                                         | Optional source IP.         |
| `created_at`     | TIMESTAMPTZ  | NOT NULL, DEFAULT NOW()                      | Audit event time.           |
