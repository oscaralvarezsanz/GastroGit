-- Runs once, when the volume is first created.
-- Flyway (V1__enable_extensions.sql) also creates ltree, so every environment ends up the same.
-- Enabling it here means you can use ltree in psql even before the backend has run.
CREATE EXTENSION IF NOT EXISTS ltree;
