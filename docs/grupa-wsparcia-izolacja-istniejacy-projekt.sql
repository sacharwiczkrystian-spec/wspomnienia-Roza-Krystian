-- LOVE Story / Grupa Wsparcia
-- DRAFT ONLY. NOT EXECUTED. Intended for a separately approved TEST environment first.
-- Apply only AFTER reviewing and applying docs/grupa-wsparcia-schemat-wstepny.sql.
-- This script deliberately grants no access to anon/authenticated/service_role.
-- It does not modify existing LOVE Story tables or the public schema.

begin;

create schema if not exists support_private;

-- Ensure the schema is not reachable through ordinary client roles.
revoke all privileges on schema support_private from public, anon, authenticated, service_role;

-- Remove any accidental existing object grants in this isolated schema.
revoke all privileges on all tables in schema support_private from public, anon, authenticated, service_role;
revoke all privileges on all sequences in schema support_private from public, anon, authenticated, service_role;
revoke all privileges on all functions in schema support_private from public, anon, authenticated, service_role;

-- Protect future objects created by the migration owner (Supabase SQL Editor commonly uses postgres).
-- Repeat for the actual migration owner if migrations run under a different database role.
alter default privileges for role postgres in schema support_private
  revoke all privileges on tables from public, anon, authenticated, service_role;
alter default privileges for role postgres in schema support_private
  revoke all privileges on sequences from public, anon, authenticated, service_role;
alter default privileges for role postgres in schema support_private
  revoke execute on functions from public, anon, authenticated, service_role;

comment on schema support_private is
  'Private Group Support data. No client/API grants. Access only after reviewed server-side authorization design.';

commit;

-- IMPORTANT:
-- 1. Do not add support_private to the Supabase Data API exposed schemas.
-- 2. Verify schema USAGE and object privileges with docs/grupa-wsparcia-testy-odbiorowe.sql.
-- 3. No participant, moderator, or service-role access is enabled by this draft.
-- 4. Do not use the project service_role key in browser code.
-- 5. This is not a complete isolation boundary against project owners, postgres,
--    dashboard operators, backups, logs, or other privileged project components.
