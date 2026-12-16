-- LOVE Story friend invitation acceptance hardening — REVIEW ONLY
-- Recipient may update only status; RLS remains authoritative.
begin;
revoke all on table public.friend_requests from anon;
revoke update on table public.friend_requests from public, anon, authenticated;
revoke update (id, from_user, to_user, created_at, updated_at) on table public.friend_requests from public, anon, authenticated;
grant update (status) on table public.friend_requests to authenticated;
commit;

-- Verify in isolated staging: recipient may change pending to accepted/declined only;
-- cannot rewrite identity fields; sender/unrelated users and anon are denied;
-- chat remains blocked until accepted and all eligibility/group/block checks pass.
