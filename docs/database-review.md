# Database Schema Review

## Proposed Tables

The proposed MVP schema contains 13 tables:

- `admin_users`
- `admin_access_requests`
- `admin_invitations`
- `admin_refresh_sessions`
- `kitabs`
- `material_files`
- `announcements`
- `events`
- `qirat_schedules`
- `notifications`
- `notification_deliveries`
- `device_installations`
- `audit_logs`

## Review Result

Schema review decisions were implemented with these selections:

1. PostgreSQL 16.
2. Prisma 7.10.1 with `@prisma/adapter-pg`.
3. `Africa/Addis_Ababa` for campus schedule interpretation.
4. The 13-table schema.
5. Refresh sessions and audit logs retained.
6. One PDF maximum and many audio files per kitab.
7. Per-installation notification delivery/read state.
8. Soft-deactivated administrators rather than administrator deletion.

## Implementation Status

The database foundation is implemented and validated. The actual PRD and Initial API Documentation remain unavailable as usable workspace files. API payload names, category names, and route contracts still require review before public/admin endpoints are implemented.

## Review Artifacts

- [Database Design](database-design.md)
- [ER Diagram](erd.md)
- [Data Dictionary](data-dictionary.md)
- [Database Decisions](database-decisions.md)

## Completed Implementation

1. Prisma dependencies and PostgreSQL adapter added.
2. `DATABASE_URL` and provisioning environment variables documented.
3. Five executable Prisma migrations applied.
4. Prisma models and relations added.
5. Rerun-safe initial-administrator provisioning added.
6. Eight database tests added and passed from a clean database.
