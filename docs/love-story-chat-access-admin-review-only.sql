-- LOVE Story Chat access/admin extension — REVIEW ONLY
-- Depends on docs/love-story-chat-backend-review-only.sql.
-- DO NOT RUN in production before adult administrator + privacy/safeguarding review.
begin;

create table if not exists public.chat_access_requests (
  user_id uuid primary key references auth.users(id) on delete cascade,
  status text not null default 'pending_approval'
    check (status in ('pending_approval','approved','rejected','revoked')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.chat_access_requests enable row level security;
revoke all on public.chat_access_requests from public, anon, authenticated;
grant select, insert on public.chat_access_requests to authenticated;

create policy chat_access_request_read_own on public.chat_access_requests
  for select to authenticated using (user_id = (select auth.uid()));
create policy chat_access_request_insert_own on public.chat_access_requests
  for insert to authenticated with check (
    user_id = (select auth.uid()) and status = 'pending_approval'
  );

create table if not exists love_story_private.chat_access_audit (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  actor_id uuid not null references auth.users(id),
  action text not null check (action in ('approved','rejected','revoked')),
  age_band text check (age_band is null or age_band in ('13_15','16_17')),
  consent_reference text,
  policy_version text not null,
  created_at timestamptz not null default now()
);
alter table love_story_private.chat_access_audit enable row level security;
revoke all on love_story_private.chat_access_audit from public, anon, authenticated;

-- The only admin authority used here is membership in the existing admin_users table.
-- Never grant membership based on user_metadata or a client-side flag.
create or replace function love_story_private.is_chat_admin()
returns boolean
language sql stable security definer
set search_path = pg_catalog, public, auth
as $$
  select auth.uid() is not null
    and exists (select 1 from public.admin_users a where a.user_id = auth.uid());
$$;
revoke all on function love_story_private.is_chat_admin() from public, anon;
grant execute on function love_story_private.is_chat_admin() to authenticated;

create or replace function public.chat_access_request()
returns text
language plpgsql security definer
set search_path = pg_catalog, public, auth
as $$
begin
  if auth.uid() is null then raise exception 'authentication required'; end if;
  insert into public.chat_access_requests(user_id, status)
  values (auth.uid(), 'pending_approval')
  on conflict (user_id) do update
    set status = case
      when public.chat_access_requests.status = 'rejected' then 'pending_approval'
      else public.chat_access_requests.status end,
        updated_at = now();
  return (select status from public.chat_access_requests where user_id = auth.uid());
end;
$$;
revoke all on function public.chat_access_request() from public, anon;
grant execute on function public.chat_access_request() to authenticated;

create or replace function public.chat_access_my_status()
returns table(status text, age_band text)
language sql stable security definer
set search_path = pg_catalog, public, auth, love_story_private
as $$
  select r.status, e.age_band
  from public.chat_access_requests r
  left join love_story_private.chat_access_eligibility e on e.user_id = r.user_id
  where r.user_id = auth.uid();
$$;
revoke all on function public.chat_access_my_status() from public, anon;
grant execute on function public.chat_access_my_status() to authenticated;

create or replace function public.admin_list_chat_access_requests()
returns table(user_id uuid, display_name text, username text, status text, created_at timestamptz)
language plpgsql security definer
set search_path = pg_catalog, public, auth, love_story_private
as $$
begin
  if not love_story_private.is_chat_admin() then raise exception 'admin only'; end if;
  return query
    select r.user_id, p.full_name, p.username, r.status, r.created_at
    from public.chat_access_requests r
    left join public.profiles p on p.id = r.user_id
    where r.status in ('pending_approval','approved','rejected','revoked')
    order by r.created_at asc;
end;
$$;
revoke all on function public.admin_list_chat_access_requests() from public, anon;
grant execute on function public.admin_list_chat_access_requests() to authenticated;

create or replace function public.admin_review_chat_access(
  p_user_id uuid,
  p_action text,
  p_age_band text default null,
  p_consent_reference text default null,
  p_policy_version text default 'LOVE-STORY-CONSENT-v1'
)
returns text
language plpgsql security definer
set search_path = pg_catalog, public, auth, love_story_private
as $$
declare v_actor uuid := auth.uid();
begin
  if v_actor is null or not love_story_private.is_chat_admin() then
    raise exception 'admin only';
  end if;
  if p_action is null or p_action not in ('approved','rejected','revoked') then
    raise exception 'invalid action';
  end if;
  if not exists (select 1 from public.chat_access_requests r where r.user_id = p_user_id) then
    raise exception 'request not found';
  end if;
  if p_action = 'approved' then
    if p_age_band is null or p_age_band not in ('13_15','16_17') then raise exception 'valid age band required'; end if;
    if length(trim(coalesce(p_consent_reference,''))) < 4 then
      raise exception 'verified consent reference required';
    end if;
    if length(trim(coalesce(p_policy_version,''))) < 3 then
      raise exception 'policy version required';
    end if;
    insert into love_story_private.chat_access_eligibility
      (user_id, age_band, approved, guardian_consent_confirmed, verified_at, approved_by)
    values (p_user_id, p_age_band, true, true, now(), v_actor)
    on conflict (user_id) do update set
      age_band = excluded.age_band,
      approved = true,
      guardian_consent_confirmed = true,
      verified_at = now(),
      approved_by = v_actor;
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
    (user_id, actor_id, action, age_band, consent_reference, policy_version)
  values
    (p_user_id, v_actor, p_action,
     case when p_action = 'approved' then p_age_band else null end,
     case when p_action = 'approved' then left(trim(p_consent_reference),120) else null end,
     left(trim(coalesce(p_policy_version,'LOVE-STORY-CONSENT-v1')),80));

  return p_action;
end;
$$;
revoke all on function public.admin_review_chat_access(uuid,text,text,text,text) from public, anon;
grant execute on function public.admin_review_chat_access(uuid,text,text,text,text) to authenticated;

-- Keep age assignment/admin review inaccessible to ordinary client writes.
revoke all on love_story_private.chat_access_eligibility from public, anon, authenticated;
revoke all on love_story_private.chat_access_audit from public, anon, authenticated;

commit;

-- Review checklist:
-- 1) Verify admin_users membership is provisioned only by trusted adult project owners.
-- 2) Verify guardian consent outside this app using a documented, lawful process.
-- 3) consent_reference is a minimal internal reference, not a document/image or sensitive data.
-- 4) Confirm policies/legal basis, age-band design, retention, appeals, incident response.
-- 5) Run RLS negative tests in isolated staging before any production migration.
