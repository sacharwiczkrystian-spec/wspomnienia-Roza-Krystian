# LOVE Story Chat — live preflight audit

**Audit date:** 2026-12-16  
**Scope:** read-only inspection of the connected Supabase project and static review of the Draft PR branch.  
**Important:** no migration, deployment, account approval, or production data change was performed.

## Verified database state

- Supabase project reports `ACTIVE_HEALTHY`, PostgreSQL 17.6.
- Existing `public.admin_users` table has `user_id uuid`; its current RLS policies restrict management to the existing admin predicate. This matches the column referenced by the proposed admin RPC, but does not itself verify the human identity or authority of an administrator.
- Existing `public.profiles` has `id`, `full_name`, `username`, and `avatar_path`; the chat client’s selected profile columns exist.
- Existing `public.friend_requests` has `from_user`, `to_user`, and `status`; its RLS lets a signed-in participant read their own relationship rows.
- None of the proposed chat objects currently exist: `public.chat_conversations`, `public.chat_messages`, `public.chat_blocks`, `public.chat_reports`, `public.chat_access_requests`, `love_story_private.chat_access_eligibility`, or `love_story_private.chat_access_audit`.
- The live migration history contains no LOVE Story Chat migration. The two SQL files in this PR are still drafts and have not been applied.
- The connected project’s Security Advisor currently reports 10 SECURITY DEFINER functions executable by `anon`, 15 executable by `authenticated`, 5 RLS-enabled tables without policies, and leaked-password protection disabled. These findings predate the proposed chat migration; each function needs individual review rather than blanket revocation.

## Findings that block launch

### 1. Broad profile-read policy

The current policy `profiles_select_for_friend_discovery` on `public.profiles` has `USING (true)` for `authenticated`. This means any signed-in user can read all profile rows through the Data API, not only accepted friends. That conflicts with the intended no-stranger-discovery model. Before launch, an adult project owner must review every feature that depends on this policy, then replace it with a least-privilege design (for example, self + accepted-friend profile reads or a narrowly scoped server-side friend-list RPC). Do not simply drop the policy without checking other portal features.

### 2. Consent verification is an external operational process

The admin RPC only records that an administrator supplied an internal reference and selected an age band. It cannot establish that a guardian actually gave valid consent or independently prove a user's age. A documented, lawful, privacy-minimizing verification process and an adult-operated review are required before any real account can be approved. Do not store identity documents or guardian contact details in the reference field.

### 3. No integration test or staging result exists

No test runs were found for the reviewed commit. The RLS test plan is a plan, not evidence that tests passed. A separate isolated staging environment with synthetic accounts is required to validate positive and negative cases, Realtime delivery, Data API grants, and administrator restrictions.

### 4. Existing security findings remain open

The existing Security Advisor warnings affect other functions and tables in this project. They are outside the chat draft’s scope and must be triaged by the adult project owner. Leaked-password protection should also be reviewed in Auth settings.

## Static review notes

- The SQL references the actual `public.admin_users.user_id` column and the existing profile columns.
- The client uses a publishable key, not a service-role key.
- The proposed eligibility and audit tables are in a non-public schema and have no client write grants.
- The admin RPCs check membership in `public.admin_users`; that membership must remain controlled by a trusted adult owner process.
- The frontend and SQL have not been exercised together. In particular, verify Data API exposure/grants for the new public tables and RPCs, and verify that `chat_messages` is actually added to `supabase_realtime` after staging migration.
- The proposed migration files create policies without defensive `DROP POLICY IF EXISTS` handling. Treat them as one-time reviewed migrations, not scripts to rerun manually after partial execution.
- The browser admin page is not evidence of consent verification; it is only an interface for a trusted reviewer.

## Release gate

Keep PR #24 in Draft. Do not merge, apply the SQL to production, publish the chat, add real eligibility records, or activate user accounts until all of the following are complete:

1. Adult project owner reviews and approves the code and privacy/safeguarding process.
2. Broad profile-read access is resolved without breaking unrelated portal features.
3. Both migrations are reviewed and applied only to isolated staging.
4. Synthetic-account RLS, RPC, Realtime, and Data API tests all pass, including negative tests.
5. The Security Advisor findings are triaged and the chat-specific checks are clean.
6. Hosting integration, moderation/report handling, retention/deletion, and incident-response procedures are ready.
7. Adult owner gives the explicit production go-live approval.

**Outcome:** preflight audit completed; production launch is not approved by this technical read-only review.


## Uzupełnienie: uprawnienia do akceptacji zaproszeń

Read-only kontrola `information_schema.column_privileges` wykazała, że role `authenticated` i `anon` mają obecnie uprawnienie UPDATE do wszystkich kolumn `public.friend_requests`. Polityka RLS odbiorcy ogranicza wiersz do własnego zaproszenia w stanie `pending`, ale nie ogranicza zmienianych kolumn. Odbiorca mógłby więc próbować zmienić również `from_user`, zachowując własne `to_user` i ustawiając status `accepted`. To może sfałszować zaakceptowaną relację.

Dodano review-only SQL `docs/love-story-friend-request-acceptance-hardening-review-only.sql`, który usuwa uprawnienia anon i ogranicza UPDATE authenticated do kolumny `status`. Nie zastosowano tej zmiany na żywej bazie. Przed wdrożeniem należy sprawdzić, czy inne ekrany portalu nie aktualizują pozostałych kolumn oraz przetestować scenariusze w staging.
