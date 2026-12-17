# LOVE Story Chat — production readiness audit (2026-12-17)

Status: READ-ONLY AUDIT COMPLETE. NOT A PRODUCTION RELEASE APPROVAL.

## Scope and method
Read-only inspection of Supabase project `khggputlakhupiypybic`, current migration history, selected RLS policies and grants, Security Advisor findings, and GitHub PR #24 on branch `portal-probny-konta`. No SQL migration, privilege change, account approval, deployment, merge, or data mutation was performed.

## Live project state
- Supabase project status: `ACTIVE_HEALTHY`; PostgreSQL 17.6.
- Migration history ends at `20261202120423 add_privacy_friendly_site_visitor_counter`.
- No migration for the proposed LOVE Story Chat tables is present in the live migration history.
- The proposed chat objects were not found in the live schema: `chat_conversations`, `chat_messages`, `chat_blocks`, `chat_reports`, `chat_access_requests`, `love_story_private.chat_access_eligibility`, `love_story_private.chat_access_audit`.
- PR #24 is open and Draft. No merge or production rollout is evidenced.

## Existing friend invitation behavior
Live RLS policies currently include:
- `friend_requests_read_participant`: sender or recipient can read their own request.
- `friend_requests_receiver_update`: only the recipient can update a pending request, and the resulting status must be `accepted` or `declined`.
- `friend_requests_send_self`: sender must equal the authenticated user and initial status must be `pending`.
- `friend_messages_read_friend` and `friend_messages_send_friend`: messages are available only to participants of an `accepted` friend request; sender must equal `auth.uid()`.

Important: this establishes the current legacy friend-message path's accepted-request check. It does not prove that the proposed new chat client and new tables work end-to-end.

The separate proposed privilege-hardening SQL revokes broad UPDATE grants and grants UPDATE on `status` only. Before applying it, inspect every existing portal feature and write path that may rely on other UPDATE columns or table privileges. Test in staging first.

## Confirmed security blocker
The live policy `profiles_select_for_friend_discovery` on `public.profiles` has `USING (true)` for `authenticated`. This permits broad authenticated profile reads under RLS. Do not leave this as-is for a minor-facing chat launch. However, do not simply drop it in production: map all portal dependencies and replace it with a least-privilege discovery policy, then regression-test unrelated features.

## Security Advisor snapshot
The current security check reported:
- 10 SECURITY DEFINER functions executable by `anon`;
- 15 SECURITY DEFINER functions executable by `authenticated`;
- leaked-password protection disabled.

These are project-wide findings, not proof that every function is exploitable. Review each function's body, grants, search_path, caller checks, and data exposure. Do not blanket-revoke permissions without dependency analysis.

## Required staging sequence
1. Create/use an isolated staging Supabase project with synthetic accounts only.
2. Review and adapt the SQL to the actual live schema and deployment conventions. The chat backend SQL must precede the admin-access SQL. Review the friend-request grant hardening separately.
3. Check idempotency, policy naming collisions, schema/table grants, Data API exposure, Realtime publication, function ACLs, SECURITY DEFINER ownership/search_path, and all referenced columns.
4. Implement a safe replacement for the broad profile-read policy after dependency mapping.
5. Run positive and negative RLS tests: sender, recipient, unrelated user, anon; pending/accepted/declined; approved/unapproved/revoked; same/different age bands; block either direction; forged IDs; non-admin RPC attempts; Realtime visibility.
6. Browser-test desktop/mobile: request, accept, decline, create first conversation, send/receive, reconnect, block, report, revoke access.
7. Triage all relevant Security Advisor findings and verify backup/restore and rollback procedures.
8. Obtain an authorized adult project owner's review of privacy, guardian-consent verification, moderation, retention/deletion, and incident response. Do not treat a client-entered reference string as proof of consent or age.
9. Only after all checks pass may the authorized adult owner approve a production release through the repository and Supabase deployment controls.

## Release decision
NO-GO for production today. The blocker is evidence-based: proposed tables and migrations are absent from production, staging tests have not been demonstrated, the broad profile-read policy remains, and project-wide security findings need triage. Keep PR #24 Draft and keep all proposed SQL review-only until the staging and adult-owner review gates are complete.
