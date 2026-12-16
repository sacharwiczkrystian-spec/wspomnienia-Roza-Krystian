-- LOVE Story / Grupa Wsparcia
-- READ-ONLY ACCEPTANCE CHECKS. Run only against the dedicated TEST project
-- after the reviewed migration has been applied. This file changes no data.
-- Expected: every listed table exists, RLS is enabled, and no anon/authenticated
-- table privileges exist before explicit reviewed policies are introduced.

select n.nspname as schema_name, c.relname as table_name,
       c.relrowsecurity as rls_enabled, c.relforcerowsecurity as rls_forced
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'support_private' and c.relkind = 'r'
order by c.relname;

select table_name, grantee, privilege_type
from information_schema.role_table_grants
where table_schema = 'support_private'
  and grantee in ('anon','authenticated','PUBLIC')
order by table_name, grantee, privilege_type;

select n.nspname as schema_name, p.proname as function_name,
       p.prosecdef as security_definer
from pg_proc p
join pg_namespace n on n.oid = p.pronamespace
where n.nspname = 'support_private'
order by p.proname;

-- Manual acceptance tests (must be executed with separate test identities):
-- 1. Anonymous client cannot read/write any support_private table.
-- 2. Authenticated participant cannot read/write tables directly.
-- 3. Participant A cannot view or change Participant B's membership or posts.
-- 4. A moderator assigned to one age band cannot access another age band.
-- 5. A moderator cannot grant roles or change their own privileges.
-- 6. Only approved membership permits access to the matching closed group.
-- 7. A pending post is invisible to other participants until moderation approves it.
-- 8. Reporters cannot read other users' reports.
-- 9. Audit records cannot be updated/deleted by client roles.
-- 10. Revoked/suspended membership loses access after token/session refresh.
-- 11. No cross-age-band query, RPC, storage object, or search path leaks records.
-- 12. Service-role credentials never appear in browser bundles, logs, or responses.
-- Do not mark the service launch-ready until every test has evidence and sign-off.


-- Additional checks for use inside an existing LOVE Story Supabase project.
-- Expected: no client/service-role schema USAGE, and no object privileges.
select
  has_schema_privilege('anon', 'support_private', 'USAGE') as anon_schema_usage,
  has_schema_privilege('authenticated', 'support_private', 'USAGE') as authenticated_schema_usage,
  has_schema_privilege('service_role', 'support_private', 'USAGE') as service_role_schema_usage;

select table_name, grantee, privilege_type
from information_schema.role_table_grants
where table_schema = 'support_private'
  and grantee in ('anon','authenticated','service_role','PUBLIC')
order by table_name, grantee, privilege_type;

-- Manual Dashboard check:
-- support_private MUST NOT appear in Project Settings / API / Exposed schemas.
-- Confirm the Data API exposed-schema list has not been broadened to include it.
-- Do not change the existing public schema or existing LOVE Story grants as part of this work.
