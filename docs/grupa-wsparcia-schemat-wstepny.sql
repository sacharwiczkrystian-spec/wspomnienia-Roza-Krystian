-- LOVE Story / Grupa Wsparcia
-- PREPARATORY DRAFT ONLY. NOT APPLIED TO ANY DATABASE.
-- Fail-closed baseline: private schema, RLS enabled, no client grants,
-- no RLS policies and no exposed RPCs. Require adult owner and security review.
begin;
create schema if not exists support_private;
create table if not exists support_private.groups (id uuid primary key default gen_random_uuid(), age_band text not null check (age_band in ('13_15','16_17','18_plus')), topic_code text not null, status text not null default 'closed' check (status in ('closed','open','archived')), created_at timestamptz not null default now());
create table if not exists support_private.memberships (id uuid primary key default gen_random_uuid(), group_id uuid not null references support_private.groups(id) on delete cascade, user_id uuid not null references auth.users(id) on delete cascade, age_band text not null check (age_band in ('13_15','16_17','18_plus')), status text not null default 'pending' check (status in ('pending','approved','rejected','suspended','withdrawn')), reviewed_by uuid references auth.users(id), reviewed_at timestamptz, created_at timestamptz not null default now(), unique (group_id,user_id));
create table if not exists support_private.posts (id uuid primary key default gen_random_uuid(), group_id uuid not null references support_private.groups(id) on delete cascade, author_id uuid not null references auth.users(id) on delete cascade, body text not null check (char_length(body) between 1 and 2000), status text not null default 'pending' check (status in ('pending','visible','hidden','removed')), created_at timestamptz not null default now(), moderated_at timestamptz, moderated_by uuid references auth.users(id));
create table if not exists support_private.reports (id uuid primary key default gen_random_uuid(), reporter_id uuid not null references auth.users(id) on delete cascade, post_id uuid references support_private.posts(id) on delete set null, category text not null check (category in ('bullying','harassment','safety_concern','privacy','spam','other')), description text check (char_length(description) <= 1500), status text not null default 'open' check (status in ('open','reviewing','actioned','closed')), created_at timestamptz not null default now(), resolved_at timestamptz, resolved_by uuid references auth.users(id));
create table if not exists support_private.moderator_roles (user_id uuid primary key references auth.users(id) on delete cascade, role text not null check (role in ('moderator','safeguarding_lead','administrator')), active boolean not null default false, granted_by uuid references auth.users(id), granted_at timestamptz not null default now());
create table if not exists support_private.moderation_actions (id uuid primary key default gen_random_uuid(), report_id uuid references support_private.reports(id) on delete set null, post_id uuid references support_private.posts(id) on delete set null, moderator_id uuid not null references auth.users(id), action_code text not null check (action_code in ('reviewed','content_hidden','content_restored','membership_suspended','membership_restored','escalated','no_action')), rationale text not null check (char_length(rationale) between 1 and 1000), created_at timestamptz not null default now());
create table if not exists support_private.audit_events (id bigint generated always as identity primary key, actor_id uuid references auth.users(id) on delete set null, event_code text not null, target_type text not null, target_id text, created_at timestamptz not null default now());
create index if not exists support_memberships_user_status_idx on support_private.memberships(user_id,status);
create index if not exists support_posts_group_status_created_idx on support_private.posts(group_id,status,created_at desc);
create index if not exists support_reports_status_created_idx on support_private.reports(status,created_at);
alter table support_private.groups enable row level security;
alter table support_private.memberships enable row level security;
alter table support_private.posts enable row level security;
alter table support_private.reports enable row level security;
alter table support_private.moderator_roles enable row level security;
alter table support_private.moderation_actions enable row level security;
alter table support_private.audit_events enable row level security;
comment on schema support_private is 'Private storage for Group Support. Do not expose through the Supabase Data API.';
comment on table support_private.audit_events is 'Audit trail placeholder; enforce append-only behavior in reviewed server-side code before launch.';
commit;