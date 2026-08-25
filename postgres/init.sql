-- Local dev only — creates the id-sdlc-base-dev placeholder user.
-- In Azure this is a Managed Identity (created by Azure AD, not SQL).
-- PostgreSQL runs this file automatically on first container start,
-- before any migrations run.

-- Create placeholder for the Azure Managed Identity.
-- In Azure this user is the AD admin — has superuser-like privileges.
-- Locally we grant equivalent permissions so migrations run identically.
-- SUPERUSER matches Azure AD admin privileges — needed for ALTER DEFAULT PRIVILEGES
CREATE USER "id-sdlc-base-dev" WITH PASSWORD 'localdev123' SUPERUSER;

-- Grant CREATE on public schema so Alembic can create its alembic_version table.
-- In Azure this user is the AD admin so it has full access already.
GRANT CREATE ON SCHEMA public TO "id-sdlc-base-dev";
GRANT USAGE ON SCHEMA public TO "id-sdlc-base-dev";
