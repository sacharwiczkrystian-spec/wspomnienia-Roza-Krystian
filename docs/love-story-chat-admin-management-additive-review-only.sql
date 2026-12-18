-- LOVE Story Chat admin management listing
-- ADDITIVE MIGRATION — REVIEW ONLY. Do not run in production without independent
-- review and approval by the authorized adult project administrator.
-- Exposes only the age-band label and request metadata to existing chat admins.
-- No guardian documents or sensitive verification details are returned.

begin;

create or replace function public.admin_list_chat_access_management()
returns table(
  user_id uuid,
  display_name text,
  username text,
  status text,
  created_at timestamptz,
  age_band text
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
    select r.user_id, p.full_name, p.username, r.status, r.created_at, e.age_band
    from public.chat_access_requests r
    left join public.profiles p on p.id = r.user_id
    left join love_story_private.chat_access_eligibility e on e.user_id = r.user_id
    order by
      case r.status when 'pending_approval' then 0 when 'approved' then 1
        when 'rejected' then 2 else 3 end,
      r.created_at asc;
end;
$fn$;

revoke all on function public.admin_list_chat_access_management() from public, anon;
grant execute on function public.admin_list_chat_access_management() to authenticated;

commit;

-- Review gates:
-- 1) Confirm love_story_private.is_chat_admin() and existing private eligibility table.
-- 2) Verify admin_users contains only authorized adult administrators.
-- 3) Test non-admin denial and admin-only visibility in isolated staging.
-- 4) Back up and obtain authorized adult administrator approval before production use.
