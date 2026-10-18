-- Baseline: PostgreSQL extensions required by the GastroGit schema.
-- ltree materialises first-parent commit ancestry (see PROJECT_PLAN.md section 4).
-- Tables are introduced in Phase 2 once the domain (Phase 1) has been approved.
CREATE EXTENSION IF NOT EXISTS ltree;
