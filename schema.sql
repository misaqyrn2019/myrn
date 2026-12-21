CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TYPE user_role AS ENUM ('support', 'product_manager', 'engineer');
CREATE TYPE bug_status AS ENUM ('submitted', 'under_review', 'approved', 'rejected');

CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    role user_role NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE bugs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    status bug_status NOT NULL DEFAULT 'submitted',
    submitter_id UUID NOT NULL REFERENCES users(id),
    reviewer_id UUID REFERENCES users(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE comments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    bug_id UUID NOT NULL REFERENCES bugs(id) ON DELETE CASCADE,
    author_id UUID NOT NULL REFERENCES users(id),
    content TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- The database cannot infer the acting user from a plain UPDATE/INSERT by itself.
-- For app/API usage, pass the acting user id into a transaction-local setting:
--   SELECT set_config('app.current_user_id', '<uuid>', true);

CREATE OR REPLACE FUNCTION current_app_user_role()
RETURNS user_role
LANGUAGE sql
STABLE
AS $$
    SELECT role
    FROM users
    WHERE id = NULLIF(current_setting('app.current_user_id', true), '')::uuid;
$$;

CREATE OR REPLACE FUNCTION validate_bug_status_change()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF OLD.status = 'submitted' AND NEW.status <> OLD.status THEN
        IF current_app_user_role() IS DISTINCT FROM 'product_manager'::user_role THEN
            RAISE EXCEPTION 'Only product_manager can move a bug from submitted';
        END IF;
    END IF;

    IF NEW.reviewer_id IS NOT NULL
       AND NOT EXISTS (
           SELECT 1 FROM users
           WHERE id = NEW.reviewer_id
             AND role = 'product_manager'
       ) THEN
        RAISE EXCEPTION 'reviewer_id must reference a product_manager';
    END IF;

    NEW.updated_at := now();
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_validate_bug_status_change
BEFORE UPDATE ON bugs
FOR EACH ROW
EXECUTE FUNCTION validate_bug_status_change();

CREATE OR REPLACE FUNCTION validate_comment_author()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM users
        WHERE id = NEW.author_id
          AND role = 'engineer'
    ) THEN
        RAISE EXCEPTION 'Only engineers can add comments';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_validate_comment_author
BEFORE INSERT OR UPDATE OF author_id ON comments
FOR EACH ROW
EXECUTE FUNCTION validate_comment_author();

CREATE INDEX idx_bugs_submitter_id ON bugs(submitter_id);
CREATE INDEX idx_bugs_reviewer_id ON bugs(reviewer_id);
CREATE INDEX idx_comments_bug_id ON comments(bug_id);
CREATE INDEX idx_comments_author_id ON comments(author_id);
