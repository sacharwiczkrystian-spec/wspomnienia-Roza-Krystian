-- LOVE Story Chat: consolidated schema candidate
-- REVIEW ONLY. NOT EXECUTED.
-- Requires independent review and approval by the authorized adult project administrator.
-- Do not run against production from this draft.
--
-- Dependencies verified in repository drafts:
--   public.friend_requests(from_user, to_user, status)
--   public.profiles(id, full_name, username)
--   public.admin_users(user_id)
-- Runtime client: love-story-chat-service.js
--
-- This migration intentionally does NOT change existing friend_requests/friend_messages,
-- profiles policies, admin membership, auth settings, or unrelated SECURITY DEFINER functions.
-- Friend-request column-level hardening remains a separate, dependency-sensitive change.

begin;

-- Fail early if the existing portal schema differs from assumptions.
do $preflight$
begin
  if to_regclass('public.friend_requests') is null then
    raise exception 'Preflight failed: public.friend_requests is missing';
  end if;
  if to_regclass('public.profiles') is null then
    raise exception 'Preflight failed: public.profiles is missing';
  end if;
  if to_regclass('public.admin_users') is null then
    raise exception 'Preflight failed: public.admin_users is missing';
  end if;

  if not exists (
    select 1 from information_schema.columns
    where table_schema='public' and table_name='friend_requests'
      and column_name='from_user' and udt_name='uuid'
  ) or not exists (
    select 1 from information_schema.columns
    where table_schema='public' and table_name='friend_requests'
      and column_name='to_user' and udt_name='uuid'
  ) or not exists (
    select 1 from information_schema.columns
    where table_schema='public' and table_name='friend_requests'
      and column_name='status'
  ) then
    raise exception 'Preflight failed: friend_requests columns/types differ from expected schema';
  end if;

  if not exists (
    select 1 from information_schema.columns
    where table_schema='public' and table_name='profiles'
      and column_name='id' and udt_name='uuid'
  ) or not exists (
    select 1 from information_schema.columns
    where table_schema='public' and table_name='profiles'
      and column_name='full_name'
  ) or not exists (
    select 1 from information_schema.columns
    where table_schema='public' and table_name='profiles'
      and column_name='username'
  ) then
    raise exception 'Preflight failed: profiles columns differ from admin panel assumptions';
  end if;

  if not exists (
    select 1 from information_schema.columns
    where table_schema='public' and table_name='admin_users'
      and column_name='user_id' and udt_name='uuid'
  ) then
    raise exception 'Preflight failed: admin_users.user_id uuid is required';
  end if;

  -- Do not silently adopt pre-existing chat objects with unknown columns or policies.
  if to_regclass('public.chat_access_requests') is not null
     or to_regclass('public.chat_blocks') is not null
     or to_regclass('public.chat_conversations') is not null
     or to_regclass('public.chat_messages') is not null
     or to_regclass('public.chat_reports') is not null
     or to_regclass('love_story_private.chat_access_eligibility') is not null
     or to_regclass('love_story_private.chat_access_audit') is not null then
    raise exception 'Preflight failed: one or more LOVE Story Chat objects already exist; inspect schema and policies before adapting this migration';
  end if;
end
$preflight$;

create schema if not exists love_story_private;
revoke all on schema love_story_private from public, anon;
grant usage on schema love_story_private to authenticated;

-- Private eligibility data: no client table privileges and no client write policies.
create table if not exists love_story_private.chat_access_eligibility (
  user_id uuid primary key references auth.users(id) on delete cascade,
  age_band text not null check (age_band in ('13_15','16_17')),
  approved boolean not null default false,
  guardian_consent_confirmed boolean not null default false,
  verified_at timestamptz,
  approved_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  constraint chat_eligibility_requires_review
    check (not approved or
      (guardian_consent_confirmed and verified_at is not null and approved_by is not null))
);
alter table love_story_private.chat_access_eligibility enable row level security;
revoke all on love_story_private.chat_access_eligibility from public, anon, authenticated;

create table if not exists public.chat_access_requests (
  user_id uuid primary key references auth.users(id) on delete cascade,
  status text not null default 'pending_approval'
    check (status in ('pending_approval','approved','rejected','revoked')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.chat_access_requests enable row level security;
revoke all on public.chat_access_requests from public, anon, authenticated;
grant select on public.chat_access_requests to authenticated;

drop policy if exists chat_access_request_read_own on public.chat_access_requests;
create policy chat_access_request_read_own on public.chat_access_requests
  for select to authenticated using (user_id = (select auth.uid()));
-- Clients submit requests only through the guarded RPC; no direct table INSERT.
drop policy if exists chat_access_request_insert_own on public.chat_access_requests;

create table if not exists love_story_private.chat_access_audit (
  id bigint generated always as identity primary key,
  user_id uuid not null,
  actor_id uuid not null,
  action text not null check (action in ('approved','rejected','revoked')),
  age_band text check (age_band is null or age_band in ('13_15','16_17')),
  consent_reference text,
  policy_version text not null,
  consent_verified boolean not null default false,
  created_at timestamptz not null default now()
);
alter table love_story_private.chat_access_audit
  add column if not exists consent_verified boolean not null default false;
alter table love_story_private.chat_access_audit enable row level security;
revoke all on love_story_private.chat_access_audit from public, anon, authenticated;

create table if not exists public.chat_blocks (
  blocker_id uuid not null references auth.users(id) on delete cascade,
  blocked_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (blocker_id, blocked_id),
  constraint chat_blocks_not_self check (blocker_id <> blocked_id)
);
alter table public.chat_blocks enable row level security;
revoke all on public.chat_blocks from public, anon, authenticated;
grant select, insert, delete on public.chat_blocks to authenticated;

drop policy if exists chat_blocks_read_own on public.chat_blocks;
create policy chat_blocks_read_own on public.chat_blocks
  for select to authenticated using ((select auth.uid()) = blocker_id);
drop policy if exists chat_blocks_insert_own on public.chat_blocks;
create policy chat_blocks_insert_own on public.chat_blocks
  for insert to authenticated with check ((select auth.uid()) = blocker_id);
drop policy if exists chat_blocks_delete_own on public.chat_blocks;
create policy chat_blocks_delete_own on public.chat_blocks
  for delete to authenticated using ((select auth.uid()) = blocker_id);

create table if not exists public.chat_conversations (
  id uuid primary key default gen_random_uuid(),
  user_low uuid not null references auth.users(id) on delete cascade,
  user_high uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  constraint chat_conversations_ordered_pair check (user_low < user_high),
  constraint chat_conversations_unique_pair unique (user_low, user_high)
);
alter table public.chat_conversations enable row level security;
revoke all on public.chat_conversations from public, anon, authenticated;
grant select, insert on public.chat_conversations to authenticated;

create table if not exists public.chat_messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.chat_conversations(id) on delete cascade,
  sender_id uuid not null references auth.users(id) on delete cascade,
  body text not null check (char_length(btrim(body)) between 1 and 2000),
  created_at timestamptz not null default now()
);
create index if not exists chat_messages_conversation_created_idx
  on public.chat_messages (conversation_id, created_at);
alter table public.chat_messages enable row level security;
revoke all on public.chat_messages from public, anon, authenticated;
grant select, insert on public.chat_messages to authenticated;

create table if not exists public.chat_reports (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.chat_conversations(id) on delete cascade,
  message_id uuid references public.chat_messages(id) on delete set null,
  reporter_id uuid not null references auth.users(id) on delete cascade,
  reported_user_id uuid not null references auth.users(id) on delete cascade,
  reason_code text not null check (reason_code in
    ('bullying','harassment','unsafe_contact','spam','other')),
  details text check (details is null or char_length(details) <= 1000),
  status text not null default 'new'
    check (status in ('new','reviewing','resolved','dismissed')),
  moderator_note text check (moderator_note is null or char_length(moderator_note) <= 1000),
  moderated_by uuid references auth.users(id),
  moderated_at timestamptz,
  updated_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  constraint chat_reports_not_self check (reporter_id <> reported_user_id)
);
create index if not exists chat_reports_status_created_idx
  on public.chat_reports (status, created_at desc);
alter table public.chat_reports enable row level security;
revoke all on public.chat_reports from public, anon, authenticated;
grant insert on public.chat_reports to authenticated;

-- Private authorization helpers. SECURITY DEFINER is required only because eligibility
-- records live in a schema with no client table privileges. Keep search_path fixed,
-- qualify relations, and grant EXECUTE only to authenticated.
create or replace function love_story_private.can_view_chat_with(p_other uuid)
returns boolean
language sql stable security definer
set search_path = pg_catalog, public, love_story_private, auth
as $fn$
  select auth.uid() is not null
    and p_other is not null
    and auth.uid() <> p_other
    and exists (
      select 1 from public.friend_requests fr
      where fr.status = 'accepted'
        and ((fr.from_user = auth.uid() and fr.to_user = p_other)
          or (fr.from_user = p_other and fr.to_user = auth.uid()))
    )
    and exists (
      select 1
      from love_story_private.chat_access_eligibility mine
      join love_story_private.chat_access_eligibility peer on peer.user_id = p_other
      where mine.user_id = auth.uid()
        and mine.approved and mine.guardian_consent_confirmed
        and mine.age_band in ('13_15','16_17')
        and peer.approved and peer.guardian_consent_confirmed
        and peer.age_band = mine.age_band
    )
    and not exists (
      select 1 from public.chat_blocks b
      where (b.blocker_id = auth.uid() and b.blocked_id = p_other)
         or (b.blocker_id = p_other and b.blocked_id = auth.uid())
    );
$fn$;

create or replace function love_story_private.can_chat_with(p_other uuid)
returns boolean
language sql stable security definer
set search_path = pg_catalog, public, love_story_private, auth
as $fn$
  select love_story_private.can_view_chat_with(p_other)
    and not exists (
      select 1 from public.chat_blocks b
      where (b.blocker_id = auth.uid() and b.blocked_id = p_other)
         or (b.blocker_id = p_other and b.blocked_id = auth.uid())
    );
$fn$;

create or replace function love_story_private.can_report_chat(
  p_conversation_id uuid, p_reported_user_id uuid, p_message_id uuid
)
returns boolean
language sql stable security definer
set search_path = pg_catalog, public, love_story_private, auth
as $fn$
  select auth.uid() is not null
    and exists (
      select 1 from public.chat_conversations c
      where c.id = p_conversation_id
        and ((c.user_low = auth.uid() and c.user_high = p_reported_user_id)
          or (c.user_high = auth.uid() and c.user_low = p_reported_user_id))
    )
    and (p_message_id is null or exists (
      select 1 from public.chat_messages m
      where m.id = p_message_id and m.conversation_id = p_conversation_id
        and m.sender_id = p_reported_user_id
    ));
$fn$;

revoke all on function love_story_private.can_view_chat_with(uuid) from public, anon;
revoke all on function love_story_private.can_chat_with(uuid) from public, anon;
revoke all on function love_story_private.can_report_chat(uuid,uuid,uuid) from public, anon;
grant execute on function love_story_private.can_view_chat_with(uuid) to authenticated;
grant execute on function love_story_private.can_chat_with(uuid) to authenticated;
grant execute on function love_story_private.can_report_chat(uuid,uuid,uuid) to authenticated;

drop policy if exists chat_conversations_read_participant on public.chat_conversations;
create policy chat_conversations_read_participant on public.chat_conversations
  for select to authenticated using (
    ((select auth.uid()) = user_low and love_story_private.can_view_chat_with(user_high))
    or ((select auth.uid()) = user_high and love_story_private.can_view_chat_with(user_low))
  );
drop policy if exists chat_conversations_create_accepted_friends on public.chat_conversations;
create policy chat_conversations_create_accepted_friends on public.chat_conversations
  for insert to authenticated with check (
    ((select auth.uid()) = user_low and love_story_private.can_chat_with(user_high))
    or ((select auth.uid()) = user_high and love_story_private.can_chat_with(user_low))
  );

drop policy if exists chat_messages_read_participant on public.chat_messages;
create policy chat_messages_read_participant on public.chat_messages
  for select to authenticated using (
    exists (
      select 1 from public.chat_conversations c
      where c.id = chat_messages.conversation_id
        and ((c.user_low = (select auth.uid()) and love_story_private.can_view_chat_with(c.user_high))
          or (c.user_high = (select auth.uid()) and love_story_private.can_view_chat_with(c.user_low)))
    )
  );
drop policy if exists chat_messages_send_as_self on public.chat_messages;
create policy chat_messages_send_as_self on public.chat_messages
  for insert to authenticated with check (
    sender_id = (select auth.uid())
    and exists (
      select 1 from public.chat_conversations c
      where c.id = chat_messages.conversation_id
        and ((c.user_low = (select auth.uid()) and love_story_private.can_chat_with(c.user_high))
          or (c.user_high = (select auth.uid()) and love_story_private.can_chat_with(c.user_low)))
    )
  );

drop policy if exists chat_reports_submit_own on public.chat_reports;
create policy chat_reports_submit_own on public.chat_reports
  for insert to authenticated with check (
    reporter_id = (select auth.uid())
    and love_story_private.can_report_chat(conversation_id, reported_user_id, message_id)
  );

-- Admin authorization uses the existing admin_users table, never user_metadata.
create or replace function love_story_private.is_chat_admin()
returns boolean
language sql stable security definer
set search_path = pg_catalog, public, auth
as $fn$
  select auth.uid() is not null
    and exists (select 1 from public.admin_users a where a.user_id = auth.uid());
$fn$;
revoke all on function love_story_private.is_chat_admin() from public, anon;
grant execute on function love_story_private.is_chat_admin() to authenticated;

create or replace function public.chat_access_request()
returns text
language plpgsql security definer
set search_path = pg_catalog, public, auth
as $fn$
declare v_status text;
begin
  if auth.uid() is null then raise exception 'authentication required'; end if;
  insert into public.chat_access_requests(user_id, status)
  values (auth.uid(), 'pending_approval')
  on conflict (user_id) do update
    set status = case
      when public.chat_access_requests.status = 'rejected' then 'pending_approval'
      else public.chat_access_requests.status end,
        updated_at = now();
  select r.status into v_status from public.chat_access_requests r
    where r.user_id = auth.uid();
  return v_status;
end;
$fn$;
revoke all on function public.chat_access_request() from public, anon;
grant execute on function public.chat_access_request() to authenticated;

create or replace function public.chat_access_my_status()
returns table(status text, age_band text)
language sql stable security definer
set search_path = pg_catalog, public, auth, love_story_private
as $fn$
  select r.status, e.age_band
  from public.chat_access_requests r
  left join love_story_private.chat_access_eligibility e on e.user_id = r.user_id
  where r.user_id = auth.uid();
$fn$;
revoke all on function public.chat_access_my_status() from public, anon;
grant execute on function public.chat_access_my_status() to authenticated;

create or replace function public.admin_list_chat_access_requests()
returns table(user_id uuid, display_name text, username text, status text, created_at timestamptz)
language plpgsql security definer
set search_path = pg_catalog, public, auth, love_story_private
as $fn$
begin
  if not love_story_private.is_chat_admin() then raise exception 'admin only'; end if;
  return query
    select r.user_id, p.full_name, p.username, r.status, r.created_at
    from public.chat_access_requests r
    left join public.profiles p on p.id = r.user_id
    order by r.created_at asc;
end;
$fn$;
revoke all on function public.admin_list_chat_access_requests() from public, anon;
grant execute on function public.admin_list_chat_access_requests() to authenticated;

-- Remove the earlier draft signature so it cannot bypass the explicit consent attestation.
drop function if exists public.admin_review_chat_access(uuid,text,text,text,text);

create or replace function public.admin_review_chat_access(
  p_user_id uuid, p_action text, p_age_band text default null,
  p_consent_reference text default null,
  p_policy_version text default 'LOVE-STORY-CONSENT-v1',
  p_consent_verified boolean default false
)
returns text
language plpgsql security definer
set search_path = pg_catalog, public, auth, love_story_private
as $fn$
declare v_actor uuid := auth.uid();
begin
  if v_actor is null or not love_story_private.is_chat_admin() then
    raise exception 'admin only';
  end if;
  if p_user_id is null or p_action is null
     or p_action not in ('approved','rejected','revoked') then
    raise exception 'invalid action';
  end if;
  if not exists (select 1 from public.chat_access_requests r where r.user_id = p_user_id) then
    raise exception 'request not found';
  end if;

  if p_action = 'approved' then
    if p_age_band is null or p_age_band not in ('13_15','16_17') then
      raise exception 'valid age band required';
    end if;
    if p_consent_verified is distinct from true then
      raise exception 'independent guardian consent verification must be explicitly confirmed';
    end if;
    if length(trim(coalesce(p_consent_reference,''))) < 4
       or length(trim(coalesce(p_consent_reference,''))) > 120 then
      raise exception 'valid minimal consent reference required';
    end if;
    if length(trim(coalesce(p_policy_version,''))) < 3 then
      raise exception 'policy version required';
    end if;

    insert into love_story_private.chat_access_eligibility
      (user_id, age_band, approved, guardian_consent_confirmed, verified_at, approved_by)
    values (p_user_id, p_age_band, true, true, now(), v_actor)
    on conflict (user_id) do update set
      age_band = excluded.age_band, approved = true,
      guardian_consent_confirmed = true, verified_at = now(), approved_by = v_actor;
  else
    update love_story_private.chat_access_eligibility
      set approved = false, guardian_consent_confirmed = false,
          verified_at = null, approved_by = v_actor
      where user_id = p_user_id;
  end if;

  update public.chat_access_requests
    set status = p_action, updated_at = now()
    where user_id = p_user_id;

  insert into love_story_private.chat_access_audit
    (user_id, actor_id, action, age_band, consent_reference, policy_version, consent_verified)
  values (p_user_id, v_actor, p_action,
    case when p_action = 'approved' then p_age_band else null end,
    case when p_action = 'approved' then left(trim(p_consent_reference),120) else null end,
    left(trim(coalesce(p_policy_version,'LOVE-STORY-CONSENT-v1')),80),
    case when p_action = 'approved' then true else false end);

  return p_action;
end;
$fn$;
revoke all on function public.admin_review_chat_access(uuid,text,text,text,text,boolean) from public, anon;
grant execute on function public.admin_review_chat_access(uuid,text,text,text,text,boolean) to authenticated;

-- Moderation queue: reports are private; only an existing admin can read or triage them.
-- The client has INSERT only. All report reads/updates go through these guarded RPCs.
create or replace function public.admin_list_chat_reports()
returns table(
  report_id uuid, conversation_id uuid, message_id uuid,
  reporter_id uuid, reported_user_id uuid, reason_code text,
  details text, report_status text, moderator_note text,
  created_at timestamptz, message_body text
)
language plpgsql
security definer
set search_path = pg_catalog, public, auth, love_story_private
as $fn$
begin
  if auth.uid() is null or not love_story_private.is_chat_admin() then
    raise exception 'admin only';
  end if;

  return query
    select r.id, r.conversation_id, r.message_id, r.reporter_id,
      r.reported_user_id, r.reason_code, r.details, r.status,
      r.moderator_note, r.created_at, m.body
    from public.chat_reports r
    left join public.chat_messages m on m.id = r.message_id
    order by case r.status when 'new' then 0 when 'reviewing' then 1 else 2 end,
      r.created_at desc;
end;
$fn$;
revoke all on function public.admin_list_chat_reports() from public, anon;
grant execute on function public.admin_list_chat_reports() to authenticated;

create or replace function public.admin_review_chat_report(
  p_report_id uuid, p_status text, p_moderator_note text default null
)
returns text
language plpgsql
security definer
set search_path = pg_catalog, public, auth, love_story_private
as $fn$
declare v_actor uuid := auth.uid();
begin
  if v_actor is null or not love_story_private.is_chat_admin() then
    raise exception 'admin only';
  end if;
  if p_report_id is null or p_status is null or p_status not in ('reviewing','resolved','dismissed') then
    raise exception 'invalid moderation action';
  end if;
  if p_moderator_note is not null and char_length(p_moderator_note) > 1000 then
    raise exception 'moderator note too long';
  end if;

  update public.chat_reports
    set status = p_status,
        moderator_note = nullif(trim(p_moderator_note), ''),
        moderated_by = v_actor,
        moderated_at = now(),
        updated_at = now()
    where id = p_report_id;

  if not found then raise exception 'report not found'; end if;
  return p_status;
end;
$fn$;
revoke all on function public.admin_review_chat_report(uuid,text,text) from public, anon;
grant execute on function public.admin_review_chat_report(uuid,text,text) to authenticated;

-- No client access to eligibility or audit rows, including authenticated users.
revoke all on love_story_private.chat_access_eligibility from public, anon, authenticated;
revoke all on love_story_private.chat_access_audit from public, anon, authenticated;

-- Supabase Data API exposure is opt-in in current platform defaults.
-- These explicit grants expose only the tables used by the client; RLS remains mandatory.
grant select, insert, delete on public.chat_blocks to authenticated;
grant select, insert on public.chat_conversations to authenticated;
grant select, insert on public.chat_messages to authenticated;
grant insert on public.chat_reports to authenticated;

-- Add message table to the existing publication if available; do not alter realtime schema.
do $realtime$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime')
     and not exists (
       select 1 from pg_publication_tables
       where pubname = 'supabase_realtime'
         and schemaname = 'public' and tablename = 'chat_messages'
     ) then
    alter publication supabase_realtime add table public.chat_messages;
  end if;
end
$realtime$;

comment on table public.chat_conversations is
  'LOVE Story Chat. RLS restricts access to approved, age-matched accepted friends.';
comment on table public.chat_messages is
  'Text-only chat messages. No client updates, deletes, or attachments in MVP.';
comment on table public.chat_reports is
  'Private reports; users can submit only. Existing admins triage through guarded RPCs.';
comment on table love_story_private.chat_access_eligibility is
  'Restricted eligibility data. Never expose through Data API or client writes.';

commit;

-- MANDATORY REVIEW GATES BEFORE ANY EXECUTION:
-- 1) Compare existing chat_* objects, columns, constraints, indexes, triggers, grants and policies.
--    CREATE TABLE IF NOT EXISTS does not repair an existing object with a different shape.
-- 2) Inspect pg_policies for any additional permissive policies on these tables; permissive
--    policies combine with OR and can silently widen access.
-- 3) Verify admin_users.user_id maps only to trusted adult project administrators.
-- 4) Confirm consent is verified outside the app; never store consent documents here.
-- 5) Verify the Data API schema exposure settings and test exact client operations.
-- 6) Test RLS negative cases, Realtime subscriptions, duplicate conversation race, revocation,
--    block in both directions, report submission, and admin-only RPCs in isolated staging.
-- 7) Run Security Advisor and inspect each SECURITY DEFINER function/ACL.
-- 8) Back up production and obtain authorized adult administrator approval before deployment.
