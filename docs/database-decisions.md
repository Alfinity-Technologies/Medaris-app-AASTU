# Database Decisions

## Review Status

Status: **Awaiting schema approval**  
Implementation: **Not started**

This document separates confirmed decisions from assumptions. No schema, migration, or application file has been changed at this stage.

## Confirmed Requirements

- Students use the mobile application without login or registration.
- The database must not contain student authentication profiles or passwords.
- Push notifications may identify anonymous mobile installations.
- Administrators authenticate before accessing the dashboard.
- Teachers and Sheikhs are administrators. They are not separate roles or entities.
- Only the `ADMIN` concept exists for authenticated users; there is no `TEACHER` database role.
- The initial administrator is provisioned separately and never through public registration.
- Public access requests contain name, email, and reason.
- Only active administrators may approve or reject requests.
- Approved requests receive a secure, expiring, single-use invitation.
- Passwords and raw invitation tokens must never be stored as plaintext.
- Duplicate administrator emails are prohibited.
- Content remains associated with valid administrators after account deactivation.
- Announcements, kitabs, schedules, and events must support publication state.
- Kitab and event content support PDF, audio, and optional event poster metadata.
- Binary PDF or audio content is not stored in PostgreSQL.

## Architectural Decisions Already Established

- PostgreSQL is the proposed relational database.
- UTC `TIMESTAMPTZ` values are used for instant-based timestamps.
- Campus dates and clock times use `Africa/Addis_Ababa` as the campus timezone.
- UUID primary keys are used for externally referenced records.
- Database-neutral lowercase snake_case column and table names are used.
- Express remains the existing backend framework.
- A migration tool will be added only after framework/database selection is reviewed.
- Public mobile reads may query only published and available records.
- Administrative actions require authorization enforced in application services and protected at endpoints.

## Proposed MVP Schema

The proposed minimum is:

1. `admin_users`
2. `admin_access_requests`
3. `admin_invitations`
4. `admin_refresh_sessions`
5. `kitabs`
6. `material_files`
7. `announcements`
8. `events`
9. `qirat_schedules`
10. `notifications`
11. `notification_deliveries`
12. `device_installations`
13. `audit_logs`

`admin_refresh_sessions` and `audit_logs` are included because they support secure account deactivation and administrative auditability without overloading content tables.

## Notifications Decision

The simplest MVP design is:

- Store global notification records in `notifications`.
- Store anonymous installations in `device_installations`.
- Store per-device delivery and read state in `notification_deliveries`.
- Match devices by their installation UUID supplied by the mobile application.
- Store push tokens because they are operational delivery identifiers, and treat them as replaceable secrets.
- Use `sent_at`, `delivered_at`, and `read_at` on the delivery record rather than a read flag on the global notification.
- Do not imply that a notification history is personalized to a named student account.

## Unresolved Questions

- The supplied PRD and API documents are not present as usable files in the workspace.
- The API should confirm public endpoint names and payload field names before route implementation.
- The project should confirm whether one PDF is mandatory for every published kitab.
- The project should confirm whether audio tracks require titles, track numbers, or duration metadata.
- The project should confirm whether notification read state is MVP-required or whether global notifications and delivery receipts are sufficient.
- The project should confirm push provider choices and token rotation behavior.
- The project should confirm whether an access request may be submitted again after rejection.

## Assumptions Requiring Confirmation

- The campus timezone is `Africa/Addis_Ababa`.
- PostgreSQL is the implementation target.
- A published kitab may have zero or more audio files.
- A published kitab may have at most one PDF file.
- Event posters use storage metadata while remaining optional.
- File availability and publication state are independent: a file can exist but remain unpublished or unavailable.
- Schedules use a calendar date plus clock start/end values in the campus timezone.
- Administrator deactivation does not delete content or audit history.
- Refresh-session records are appropriate for revocable administrator authentication.

## Resolved Conflicts

- `Teacher` and `Admin` are not separate entities.
- `Sheikh` is not a separate role.
- Mobile users are anonymous installations, not database accounts.
- A notification is global; read/unread state belongs to a delivery record only.

## Technology Trade-Offs

### PostgreSQL

Advantages:

- Native UUID support.
- Enforced check constraints and partial unique indexes.
- Transactions and foreign keys.
- Strong fit for production relational integrity.

Trade-off:

- Requires a managed or separately configured database server.

### Migration Option: Prisma

Advantages:

- Typed models and migrations integrated with Node.js/TypeScript.
- Clear relationship and constraint definitions.

Trade-offs:

- Less direct visibility of advanced PostgreSQL constraints.
- Raw SQL may still be required for partial unique indexes or database extensions.

### Selected: Prisma

Prisma was selected for the existing CommonJS Express API.

Advantages:

- Typed generated client.
- Executable migrations and schema relationships.
- Straightforward clean-database reset and migration replay.

Trade-offs:

- Advanced PostgreSQL constraints use separate SQL migration statements.
- The PostgreSQL driver adapter is required in Prisma 7 runtime configuration.

The implementation uses Prisma 7.10.1 with `@prisma/adapter-pg`, PostgreSQL 16, and a PostgreSQL 16 SQL migration layer for partial indexes and triggers.

## Future Considerations

- Content localization for Amharic and English.
- Content categories maintained in normalized lookup tables if categories become configurable.
- Object-storage lifecycle, virus scanning, and signed download URLs.
- Push delivery provider integration and token cleanup.
- Login breach controls, MFA, and password expiration policy.
- Retention and purge policy for old installations and delivery records.
