# LOVE Story Chat — release preparation checklist

Status: PREPARED FOR REVIEW; NOT APPROVED FOR PRODUCTION.

## Current release boundary

- Work is on branch `portal-probny-konta`.
- Pull request #24 remains a Draft.
- The two chat SQL migrations and the friend-request privilege hardening SQL are review-only files.
- No migration has been applied to the live Supabase project.
- No real account has been approved and no production chat access has been enabled.
- No staging integration tests have been run.

## Required order before launch

1. Adult project owner reviews PR #24 and confirms ownership of the GitHub and Supabase projects.
2. Review privacy, safeguarding, guardian-consent verification, moderation, retention/deletion, and incident-response procedures.
3. Review all dependencies on `public.profiles` and replace the broad authenticated profile-read policy with least-privilege access without breaking unrelated portal features.
4. Review every existing `friend_requests` RLS policy and every portal write path. Confirm recipient-only pending-to-accepted/declined transition.
5. Apply the review-only SQL files to an isolated staging project, in dependency order:
   - `docs/love-story-chat-backend-review-only.sql`
   - `docs/love-story-chat-access-admin-review-only.sql`
   - `docs/love-story-friend-request-acceptance-hardening-review-only.sql`
6. Run negative and positive RLS tests using synthetic accounts only:
   - sender, recipient, unrelated user, and anon;
   - pending, accepted, declined invitations;
   - unapproved accounts and revoked accounts;
   - matching and mismatched age bands;
   - block in either direction;
   - forged sender/conversation/message identifiers;
   - direct RPC attempts by non-admin users;
   - Realtime visibility and Data API exposure.
7. Test the complete browser flow on desktop and mobile, including sign-in/out, invite acceptance/decline, first message, reconnect, block, report, and revoked access.
8. Resolve all chat-specific Security Advisor findings and triage pre-existing project findings.
9. Confirm hosting serves the intended HTML/module paths and that the production entry point links to the chat only after release approval.
10. Obtain a separate explicit production go-live approval from the adult project owner. Only then merge and apply reviewed migrations using the owner's deployment process.
11. After deployment, smoke-test with controlled test accounts, inspect logs, and retain a rollback plan.

## Rollback plan to prepare before migration

- Take a verified database backup and record current migration state.
- Keep the old portal entry point and chat feature disabled until smoke tests pass.
- Prepare a forward-fix or reviewed rollback migration for every created table, policy, function, grant, and Realtime publication change.
- If any authorization test fails, disable the chat entry point and stop onboarding; do not weaken RLS to make the UI work.
- Preserve audit records required for security review; do not delete user reports as part of routine rollback.

## Known technical blockers

- The live `public.profiles` policy `profiles_select_for_friend_discovery` currently permits authenticated broad reads.
- The current live `friend_requests` update grants are broader than the intended recipient-only status update; the hardening file must be checked against other portal features.
- The proposed chat objects do not exist in the live database.
- The admin panel is an interface, not proof of guardian consent or age.
- No staging migration, browser integration test, or automated workflow result has yet demonstrated the implementation.
- Existing Security Advisor findings must be triaged by the project owner.

## Release decision

Do not merge, deploy, run production SQL, or approve real users based solely on this checklist. It is a preparation artifact, not evidence of adult authorization or successful testing.
