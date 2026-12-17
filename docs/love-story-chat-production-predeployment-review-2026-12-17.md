# LOVE Story Chat — production pre-deployment review (2026-12-17)

**Decision: NO-GO for production execution.** This is a read-only preflight plus repository preparation. No SQL migration was executed and no production data or schema was changed.

## Live project facts checked

- Supabase project `khggputlakhupiypybic`, region `eu-west-1`, reported healthy in the prior preflight.
- Existing portal objects include `public.profiles`, `public.friend_requests`, `public.friend_messages`, and `public.admin_users`.
- `public.admin_users.user_id` exists as UUID. This confirms schema shape only, not the identity or adult authority of any administrator.
- A fresh catalog query returned no `chat_*` relations in `public` or `love_story_private`.
- The migration history contains no LOVE Story Chat migration.
- Existing `profiles_select_for_friend_discovery` is a permissive authenticated SELECT policy with `USING (true)`. This allows broad profile reads and conflicts with a strict interpretation of “no public stranger discovery”. It predates this chat candidate and was not changed.
- Existing `friend_requests` also has a moderator SELECT policy for accepted requests. Existing policies combine permissively; the complete policy set must be considered when changing privacy rules.

## Repository changes prepared

Branch: `portal-probny-konta`  
PR: [#24 — LOVE Story Chat, Supabase and admin age approval](https://github.com/sacharwiczkrystian-spec/wspomnienia-Roza-Krystian/pull/24)

1. `docs/love-story-chat-consolidated-review-only.sql`
   - Added the missing authenticated EXECUTE grant for `chat_access_my_status()`.
   - Added explicit `p_consent_verified` attestation to the admin approval RPC.
   - Added `consent_verified` to the private audit table.
   - Removes the earlier draft RPC signature so the older overload cannot bypass the attestation.
2. `love-story-chat-admin.html`
   - Requires an explicit administrator checkbox confirming independent guardian-consent verification before approval.
3. `love-story-chat.html`
   - No longer claims that a moderation workflow is operational after report submission.
4. `docs/love-story-chat-consolidated-migration-review.md`
   - Updated with the fixes and live privacy finding.

## Remaining blockers before any production deployment

1. **Adult administrator identity and authority:** independently verify through the project owner/admin process. A chat message is not an identity check or an auditable deployment approval.
2. **Guardian consent and age verification:** define and operate a lawful, documented verification procedure outside the user-facing form. The RPC checkbox records an administrator attestation; it does not prove consent by itself.
3. **Profile privacy:** review dependencies on `profiles_select_for_friend_discovery` and replace broad profile visibility with a least-privilege model without breaking existing portal flows.
4. **RLS and grants:** inspect every existing and proposed policy, role grant, table owner, function owner, SECURITY DEFINER ACL, fixed search_path, and Data API exposure. Additional permissive policies can widen access through OR semantics.
5. **Moderation:** implement a separately authorized moderator queue and audited review process for `chat_reports`. Until then, reports can be submitted but cannot be actioned through this candidate.
6. **Testing:** execute the negative and positive test plan in an isolated staging project using dedicated test accounts. Cover anonymous access, pending/rejected/revoked access, age-band mismatch, non-friend, block in either direction, forged sender, cross-conversation message access, admin-only RPCs, duplicate conversation race, Realtime authorization, and revocation.
7. **Operational controls:** confirm backups/restore path, rollback plan, monitoring, rate limits, retention/deletion policy, incident handling, and privacy/safeguarding review.
8. **Portal integration:** identify the actual navigation entry point and add a link only after route and access behavior are confirmed.

## Required verification after the candidate is corrected

- Re-fetch and review the exact PR head and diff.
- Validate the migration against catalog metadata and SQL parser in a disposable database.
- Apply only to an isolated staging project after authorized adult administrator approval.
- Run the complete RLS test suite with at least two eligible test accounts and one unrelated account.
- Verify frontend RPC names/argument names against the deployed function signatures.
- Run Supabase Security Advisor and manually inspect each reported SECURITY DEFINER function; do not blanket-revoke.
- Obtain a fresh backup and a separate explicit deployment approval before production.

## What was not done

- No migration was applied to production.
- No table, policy, function, grant, or Realtime publication was changed in production.
- No account was approved, rejected, or assigned an age band.
- No deployment or PR merge was performed.
- No end-to-end browser test was claimed or performed.

The candidate remains **review-only / not production-ready**.
