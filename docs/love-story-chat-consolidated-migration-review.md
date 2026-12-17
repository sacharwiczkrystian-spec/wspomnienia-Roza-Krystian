# LOVE Story Chat — consolidated migration review

**Status: REVIEW ONLY / NOT EXECUTED / NOT PRODUCTION-READY.**

The consolidated SQL candidate is in `docs/love-story-chat-consolidated-review-only.sql`.

## What it contains

- Seven requested data objects: conversations, messages, blocks, reports, access requests, private eligibility, and private audit.
- RLS policies and least-privilege table grants for the client operations currently used by `love-story-chat-service.js`.
- Private authorization helpers for accepted friendship, approved access, matching age band, and blocks.
- Admin RPCs that rely on the existing `public.admin_users.user_id` membership table and require an explicit consent-verification attestation at approval time.
- Optional registration of `public.chat_messages` in the existing `supabase_realtime` publication.

## Important boundaries

- It does not alter `friend_requests`, `friend_messages`, existing profile policies, admin membership, or unrelated project functions.
- Friend-request column-level hardening remains separate because it can affect other portal features.
- The SQL does not prove a user's age or guardian consent. An authorized administrator must verify these independently, tick the explicit attestation in the admin panel, and record only a minimal opaque reference. The attestation is an auditable administrator statement, not automated proof.
- User-facing chat reports are insert-only. A separately designed, audited moderation workflow is still needed before staff can inspect or action reports.
- The existing broad profile discovery policy remains a separate privacy finding and must be reviewed with portal dependencies.

## Required checks before execution

1. Confirm actual live schema matches all preflight assumptions, including `admin_users.user_id` and profile columns.
2. Inspect any pre-existing `chat_*` objects and all their RLS policies. Extra permissive policies can widen access because PostgreSQL combines permissive policies with OR.
3. Review all SECURITY DEFINER functions and grants, including their owners and fixed search paths.
4. Verify Data API exposure settings. Current Supabase platform defaults require explicit grants for newly created public tables; the SQL grants only the client-required operations.
5. Test on an isolated staging project with at least two eligible test accounts and one unrelated account.
6. Verify denial for unapproved accounts, mismatched age bands, unaccepted friendships, blocks in either direction, forged sender IDs, foreign conversation IDs, anonymous access, and non-admin RPC calls.
7. Verify Realtime delivery respects the same row access rules and that revoked access stops future access.
8. Obtain backup, privacy/safeguarding review, and explicit approval from the authorized adult project administrator before any production change.

## Additional static-review fixes

- Granted `EXECUTE` on `public.chat_access_my_status()` to `authenticated`; without this, the current chat client cannot read its own access status.
- Added required `p_consent_verified = true` to the approval RPC and a corresponding explicit checkbox in the admin panel.
- Added `consent_verified` to the private audit record.

## Current status

This file is a reviewed candidate draft only. It has not been run against staging or production, and no database objects have been created by this commit. A live read-only check on 2026-12-17 confirmed no `chat_*` tables or `love_story_private` chat objects exist yet. The live `profiles_select_for_friend_discovery` policy still has `USING (true)` for authenticated users; this is a separate privacy issue and must be addressed with a dependency-aware portal review before production launch.
