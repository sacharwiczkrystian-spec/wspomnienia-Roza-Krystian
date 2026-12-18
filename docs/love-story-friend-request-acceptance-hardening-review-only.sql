-- LOVE Story friend invitation acceptance hardening — REVIEW ONLY
-- Recipient may update only status; RLS remains authoritative.
-- Verify all other portal features before applying this privilege change.
begin;
revoke all on table public.friend_requests from anon;
revoke update on table public.friend_requests from public, anon, authenticated;
-- Also clear any pre-existing column-level grants, including status itself.
revoke update (id, from_user, to_user, status, created_at, updated_at)
  on table public.friend_requests from public, anon, authenticated;
grant update (status) on table public.friend_requests to authenticated;
commit;

-- Verify in isolated staging:
-- 1) Recipient can change only pending -> accepted/declined.
-- 2) Recipient cannot change from_user, to_user, id, created_at, updated_at.
-- 3) Sender and unrelated authenticated users cannot accept/decline.
-- 4) anon has no read/insert/update/delete privilege.
-- 5) Chat remains denied before acceptance and after decline.
-- 6) After acceptance, chat still requires both accounts approved, same age band,
--    and no block in either direction.
-- 7) Check other portal features for dependencies on friend_requests UPDATE.
