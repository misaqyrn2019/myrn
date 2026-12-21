# Bug Review Database

A small database-design project based on the **Mission Database / Become the database architect** exercise.

## Reference image

![Mission Database reference](docs/mission-database-reference.jpg)

## Scenario

- Support agents submit bugs.
- Product Managers (PMs) review bugs.
- Engineers add comments to bugs.

## Deliverables covered

1. Records: `Users`, `Bugs`, `Comments`
2. Fields and SQL data types for every record
3. Relationship: one Bug has many Comments
4. Validation rule: only a Product Manager can move a bug from `submitted` to another status
5. Permission rule: only Engineers can add comments

## Files

- [Database design](docs/database-design.md)
- [Original requirements summary](docs/source-notes-fa.md)
- [Reference image](docs/mission-database-reference.jpg)
- [PostgreSQL schema](schema.sql)

## Core model

### Users

| Field | Type | Relation |
|---|---|---|
| `id` | UUID | Primary Key |
| `name` | VARCHAR(100) | — |
| `email` | VARCHAR(255) | Unique |
| `role` | ENUM: support / product_manager / engineer | — |
| `created_at` | TIMESTAMPTZ | — |

### Bugs

| Field | Type | Relation |
|---|---|---|
| `id` | UUID | Primary Key |
| `title` | VARCHAR(255) | — |
| `description` | TEXT | — |
| `status` | ENUM: submitted / under_review / approved / rejected | — |
| `submitter_id` | UUID | FK → `Users.id` |
| `reviewer_id` | UUID, nullable | FK → `Users.id` |
| `created_at` | TIMESTAMPTZ | — |
| `updated_at` | TIMESTAMPTZ | — |

### Comments

| Field | Type | Relation |
|---|---|---|
| `id` | UUID | Primary Key |
| `bug_id` | UUID | FK → `Bugs.id` |
| `author_id` | UUID | FK → `Users.id` |
| `content` | TEXT | — |
| `created_at` | TIMESTAMPTZ | — |

## Main relationships

- `Users.id` → `Bugs.submitter_id`: one user can submit many bugs
- `Users.id` → `Bugs.reviewer_id`: one PM can review many bugs
- `Bugs.id` → `Comments.bug_id`: one bug can have many comments
- `Users.id` → `Comments.author_id`: one engineer can write many comments

## Rules

### Validation

A bug can leave the `submitted` status only when the acting user has role `product_manager`.

### Permission

Only users with role `engineer` may add comments.

The PostgreSQL implementation is in `schema.sql`.
