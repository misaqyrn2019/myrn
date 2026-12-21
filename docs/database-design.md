# Database Design

## 1) Users

| Field | Data type | Constraints / Relation |
|---|---|---|
| id | UUID | Primary Key |
| name | VARCHAR(100) | NOT NULL |
| email | VARCHAR(255) | NOT NULL, UNIQUE |
| role | ENUM(user_role) | support / product_manager / engineer |
| created_at | TIMESTAMPTZ | NOT NULL, default now() |

## 2) Bugs

| Field | Data type | Constraints / Relation |
|---|---|---|
| id | UUID | Primary Key |
| title | VARCHAR(255) | NOT NULL |
| description | TEXT | NOT NULL |
| status | ENUM(bug_status) | submitted / under_review / approved / rejected |
| submitter_id | UUID | FK -> users.id |
| reviewer_id | UUID | nullable FK -> users.id |
| created_at | TIMESTAMPTZ | NOT NULL, default now() |
| updated_at | TIMESTAMPTZ | NOT NULL, default now() |

## 3) Comments

| Field | Data type | Constraints / Relation |
|---|---|---|
| id | UUID | Primary Key |
| bug_id | UUID | FK -> bugs.id |
| author_id | UUID | FK -> users.id |
| content | TEXT | NOT NULL |
| created_at | TIMESTAMPTZ | NOT NULL, default now() |

## Relations

- User 1 -> N Bugs via `bugs.submitter_id`
- Product Manager 1 -> N Bugs via `bugs.reviewer_id`
- Bug 1 -> N Comments via `comments.bug_id`
- Engineer 1 -> N Comments via `comments.author_id`

## Business rules

### Validation
Only a user with role `product_manager` may change a bug status from `submitted` to another state.

### Permission
Only a user with role `engineer` may create a comment.

### Reviewer constraint
If `reviewer_id` is set, the referenced user should have role `product_manager`.
