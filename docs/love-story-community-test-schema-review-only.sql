-- LOVE Story community module — REVIEW-ONLY SQL DRAFT
-- NOT EXECUTED. Do not run against the existing LOVE Story production project.
-- Intended only for a separately approved test project with fictional accounts.
-- The schema is deliberately not exposed to the Supabase Data API and has no client grants.
-- A reviewed API/Edge Function layer and moderator workflow are still required.

begin;

create schema if not exists community_private;
revoke all on schema community_private from public, anon, authenticated;

create table if not exists community_private.posts (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null references auth.users(id) on delete cascade,
  body text not null check (char_length(btrim(body)) between 1 and 1000),
  status text not null default 'pending'
    check (status in ('pending', 'visible', 'hidden', 'removed')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists posts_status_created_idx
  on community_private.posts(status, created_at desc);
create index if not exists posts_author_created_idx
  on community_private.posts(author_id, created_at desc);

create table if not exists community_private.likes (
  post_id uuid not null references community_private.posts(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (post_id, user_id)
);

create table if not exists community_private.groups (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique check (slug ~ '^[a-z0-9-]{2,60}$'),
  title text not null check (char_length(btrim(title)) between 2 and 80),
  description text not null default '' check (char_length(description) <= 500),
  status text not null default 'draft' check (status in ('draft', 'active', 'archived')),
  created_at timestamptz not null default now()
);

create table if not exists community_private.memberships (
  group_id uuid not null references community_private.groups(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  status text not null default 'active' check (status in ('active', 'left', 'removed')),
  joined_at timestamptz not null default now(),
  primary key (group_id, user_id)
);

create table if not exists community_private.reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid not null references auth.users(id) on delete cascade,
  target_type text not null check (target_type in ('post', 'group')),
  target_id uuid not null,
  reason_code text not null check (reason_code in ('spam', 'harassment', 'personal_data', 'unsafe', 'other')),
  details text not null default '' check (char_length(details) <= 1000),
  status text not null default 'open' check (status in ('open', 'reviewing', 'resolved', 'dismissed')),
  created_at timestamptz not null default now()
);

create table if not exists community_private.blocks (
  blocker_id uuid not null references auth.users(id) on delete cascade,
  blocked_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (blocker_id, blocked_id),
  check (blocker_id <> blocked_id)
);

-- Moderation audit is write-protected from client roles. A separately reviewed
-- privileged moderation service must be designed before any moderator actions exist.
create table if not exists community_private.moderation_audit (
  id bigint generated always as identity primary key,
  moderator_id uuid not null references auth.users(id),
  target_type text not null,
  target_id uuid not null,
  action text not null,
  reason text not null default '',
  created_at timestamptz not null default now()
);

alter table community_private.posts enable row level security;
alter table community_private.likes enable row level security;
alter table community_private.groups enable row level security;
alter table community_private.memberships enable row level security;
alter table community_private.reports enable row level security;
alter table community_private.blocks enable row level security;
alter table community_private.moderation_audit enable row level security;

-- Baseline policies document the intended ownership model. They do not make
-- this private schema reachable through the Data API; explicit reviewed grants
-- and API exposure are intentionally omitted.

create policy posts_read_visible_or_own_pending
on community_private.posts for select to authenticated
using (
  status = 'visible'
  or (select auth.uid()) = author_id
);

create policy posts_insert_own_pending
on community_private.posts for insert to authenticated
with check (
  (select auth.uid()) = author_id
  and status = 'pending'
);

create policy posts_update_own_pending
on community_private.posts for update to authenticated
using (
  (select auth.uid()) = author_id and status = 'pending'
)
with check (
  (select auth.uid()) = author_id and status = 'pending'
);

create policy posts_delete_own_pending
on community_private.posts for delete to authenticated
using (
  (select auth.uid()) = author_id and status = 'pending'
);

create policy likes_read_visible_posts
on community_private.likes for select to authenticated
using (
  exists (
    select 1 from community_private.posts p
    where p.id = post_id and p.status = 'visible'
  )
);

create policy likes_insert_self_on_visible_post
on community_private.likes for insert to authenticated
with check (
  (select auth.uid()) = user_id
  and exists (
    select 1 from community_private.posts p
    where p.id = post_id and p.status = 'visible'
  )
);

create policy likes_delete_self
on community_private.likes for delete to authenticated
using ((select auth.uid()) = user_id);

create policy groups_read_active
on community_private.groups for select to authenticated
using (status = 'active');

create policy memberships_read_self
on community_private.memberships for select to authenticated
using ((select auth.uid()) = user_id);

create policy memberships_join_self_active_group
on community_private.memberships for insert to authenticated
with check (
  (select auth.uid()) = user_id
  and status = 'active'
  and exists (
    select 1 from community_private.groups g
    where g.id = group_id and g.status = 'active'
  )
);

create policy memberships_leave_self
on community_private.memberships for delete to authenticated
using ((select auth.uid()) = user_id);

create policy reports_create_self
on community_private.reports for insert to authenticated
with check ((select auth.uid()) = reporter_id);

create policy reports_read_own
on community_private.reports for select to authenticated
using ((select auth.uid()) = reporter_id);

create policy blocks_read_self
on community_private.blocks for select to authenticated
using ((select auth.uid()) = blocker_id);

create policy blocks_create_self
on community_private.blocks for insert to authenticated
with check ((select auth.uid()) = blocker_id);

create policy blocks_delete_self
on community_private.blocks for delete to authenticated
using ((select auth.uid()) = blocker_id);

-- No client-facing policies or grants for moderator audit.
revoke all on all tables in schema community_private from public, anon, authenticated;
revoke all on all sequences in schema community_private from public, anon, authenticated;

comment on schema community_private is
  'Private draft schema for LOVE Story community features. Not exposed to Data API.';

commit;
