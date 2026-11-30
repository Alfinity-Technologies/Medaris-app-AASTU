# Campus Medresa ER Diagram

```mermaid
erDiagram
    admin_users ||--o{ admin_access_requests : reviews
    admin_access_requests ||--o| admin_invitations : approved_request
    admin_users ||--o{ admin_refresh_sessions : owns

    admin_users ||--o{ kitabs : uploads
    admin_users o|--o{ kitabs : teaches
    kitabs ||--o{ material_files : contains

    admin_users ||--o{ announcements : creates
    admin_users ||--o{ events : creates
    admin_users o|--o{ qirat_schedules : manages
    kitabs o|--o{ qirat_schedules : referenced_by

    admin_users ||--o{ notifications : publishes
    notifications ||--o{ notification_deliveries : generates
    device_installations ||--o{ notification_deliveries : receives

    admin_users o|--o{ audit_logs : acts

    admin_users {
        uuid id PK
        varchar name
        varchar email UK
        text password_hash
        boolean is_active
        timestamptz last_login_at
        timestamptz created_at
        timestamptz updated_at
    }

    admin_access_requests {
        uuid id PK
        varchar name
        varchar email
        text reason
        varchar status
        timestamptz requested_at
        timestamptz reviewed_at
        uuid reviewed_by_id FK
        text review_notes
    }

    admin_invitations {
        uuid id PK
        uuid access_request_id FK
        uuid created_by_id FK
        varchar token_hash UK
        timestamptz expires_at
        timestamptz accepted_at
        timestamptz revoked_at
        uuid accepted_admin_id FK
        timestamptz created_at
    }

    admin_refresh_sessions {
        uuid id PK
        uuid admin_id FK
        varchar token_hash UK
        timestamptz expires_at
        timestamptz revoked_at
        timestamptz created_at
        varchar ip_address
        text user_agent
    }

    kitabs {
        uuid id PK
        varchar title
        text description
        uuid teacher_admin_id FK
        uuid uploading_admin_id FK
        boolean is_current
        varchar publication_status
        timestamptz published_at
        timestamptz created_at
        timestamptz updated_at
    }

    material_files {
        uuid id PK
        uuid kitab_id FK
        uuid uploading_admin_id FK
        varchar file_name
        varchar file_role
        varchar mime_type
        bigint file_size_bytes
        text storage_key UK
        integer duration_seconds
        boolean is_available
        varchar publication_status
        integer track_number
        timestamptz created_at
        timestamptz updated_at
    }

    announcements {
        uuid id PK
        varchar title
        text body
        varchar category
        varchar publication_status
        timestamptz published_at
        uuid created_by_id FK
        uuid updated_by_id FK
        timestamptz created_at
        timestamptz updated_at
    }

    events {
        uuid id PK
        varchar title
        text description
        varchar event_type
        timestamptz starts_at
        timestamptz ends_at
        varchar location
        varchar publication_status
        timestamptz published_at
        varchar poster_file_name
        varchar poster_mime_type
        bigint poster_file_size_bytes
        text poster_storage_key
        uuid created_by_id FK
        timestamptz created_at
        timestamptz updated_at
    }

    qirat_schedules {
        uuid id PK
        uuid kitab_id FK
        varchar lesson_title
        date lesson_date
        time start_time
        time end_time
        varchar location
        varchar status
        uuid managing_admin_id FK
        timestamptz created_at
        timestamptz updated_at
    }

    notifications {
        uuid id PK
        varchar title
        text body
        varchar notification_type
        varchar publication_status
        timestamptz published_at
        uuid announcement_id FK
        uuid kitab_id FK
        uuid event_id FK
        uuid created_by_id FK
        timestamptz created_at
    }

    notification_deliveries {
        uuid id PK
        uuid notification_id FK
        uuid device_installation_id FK
        timestamptz sent_at
        timestamptz delivered_at
        timestamptz read_at
        varchar delivery_status
        text failure_reason
        timestamptz created_at
        timestamptz updated_at
    }

    device_installations {
        uuid id PK
        uuid installation_uuid UK
        varchar push_token UK
        varchar platform
        varchar language_code
        boolean notification_enabled
        boolean announcement_notifications_enabled
        boolean kitab_notifications_enabled
        boolean event_notifications_enabled
        timestamptz last_seen_at
        timestamptz created_at
        timestamptz updated_at
    }

    audit_logs {
        uuid id PK
        uuid actor_admin_id FK
        varchar action
        varchar entity_type
        uuid entity_id
        jsonb metadata
        varchar ip_address
        timestamptz created_at
    }
```
