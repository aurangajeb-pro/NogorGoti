# Database design

The diagram shows all 13 tables and their foreign keys. Solid lines indicate where a parent key forms part of a child table's primary key. The stop reference in `route_stops` is a foreign key outside that table's primary key.

```mermaid
erDiagram
    companies ||..o{ transport : owns
    routes ||--o{ served_by : assigned
    transport ||--o{ served_by : serves
    routes ||--o{ route_stops : sequences
    stops ||..o{ route_stops : appears_in
    stops ||..o{ fares : origin
    stops ||..o{ fares : destination
    stops ||..o{ fare_logs : origin
    stops ||..o{ fare_logs : destination
    users ||..o{ fare_logs : reports
    users ||..o| student_verifications : requests
    users ||..o{ forum_posts : writes
    users ||..o{ forum_replies : writes
    forum_posts ||..o{ forum_replies : contains
    users ||..o{ feedback : submits
    companies |o..o{ feedback : receives
    transport |o..o{ feedback : receives
    routes |o..o{ feedback : receives

    companies {
        int company_id PK
    }
    transport {
        int transport_id PK
        int company_id FK
    }
    routes {
        int route_id PK
        varchar route_number UK
    }
    stops {
        int stop_id PK
    }
    served_by {
        int route_id PK, FK
        int transport_id PK, FK
    }
    route_stops {
        int route_id PK, FK
        int stop_sequence PK
        int stop_id FK
        decimal distance_from_previous
    }
    fares {
        int fare_id PK
        varchar transport_type
        int origin_stop_id FK
        int destination_stop_id FK
        decimal standard_fare
        decimal student_fare
    }
    fare_logs {
        int fare_log_id PK
        int origin_stop_id FK
        int destination_stop_id FK
        int user_id FK
        decimal amount_paid
    }
    users {
        int user_id PK
        enum role
    }
    student_verifications {
        int verification_id PK
        int user_id FK, UK
        enum verification_status
    }
    forum_posts {
        int post_id PK
        int user_id FK
    }
    forum_replies {
        int reply_id PK
        int user_id FK
        int post_id FK
    }
    feedback {
        int feedback_id PK
        int user_id FK
        int transport_id FK
        int company_id FK
        int route_id FK
        enum feedback_type
    }
```

- `route_stops` uses `(route_id, stop_sequence)` as its primary key. The same stop can therefore appear at several positions on a route at the schema level.
- `fares` enforces uniqueness for `(transport_type, origin_stop_id, destination_stop_id)`. `fare_logs` references the stop pair directly, so several riders can submit reports for the same journey.
- Each user can have at most one verification record. Feedback stores ratings and complaints in one table. The three target foreign keys are nullable, and the API requires exactly one target when accepting a rating or complaint.
- All foreign keys use `ON DELETE CASCADE`. Deleting a parent record can also remove dependent records such as route stops, associated fare records, or replies.

[Schema SQL](../database/schema.sql) · [Synthetic data](../database/demo.sql)
