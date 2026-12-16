-- LOVE Story Chat MVP — REVIEW ONLY
-- NIE URUCHAMIAĆ na produkcji bez odbioru dorosłego administratora,
-- przeglądu prywatności/ochrony małoletnich i testów RLS.
-- Ten szkic tworzy oddzielne tabele; nie modyfikuje friend_messages ani friend_requests.
-- Wymaga istniejącej tabeli public.friend_requests (from_user, to_user, status).

begin;

create schema if not exists love_story_private;
revoke all on schema love_story_private from public, anon, authenticated;
grant usage on schema love_story_private to authenticated;

-- Dostęp do czatu jest domyślnie zamknięty.
-- Wiersze mogą być nadawane wyłącznie przez zatwierdzony, zaufany proces administracyjny.
-- Nie dodawać polityki INSERT/UPDATE dla authenticated ani anon.
create table if not exists love_story_private.chat_access_eligibility (
  user_id uuid primary key references auth.users(id) on delete cascade,
  age_band text not null check (age_band in ('13_15', '16_17')),
  approved boolean not null default false,
  guardian_consent_confirmed boolean not null default false,
  verified_at timestamptz,
  approved_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  constraint chat_eligibility_requires_review
    check (not approved or (guardian_consent_confirmed and verified_at is not null and approved_by is not null))
);

alter table love_story_private.chat_access_eligibility enable row level security;
revoke all on love_story_private.chat_access_eligibility from public, anon, authenticated;

-- Blokady są oddzielone od listy znajomych. Każdy użytkownik zarządza tylko własnymi blokadami.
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

create policy chat_blocks_read_own
  on public.chat_blocks for select to authenticated
  using ((select auth.uid()) = blocker_id);

create policy chat_blocks_insert_own
  on public.chat_blocks for insert to authenticated
  with check ((select auth.uid()) = blocker_id);

create policy chat_blocks_delete_own
  on public.chat_blocks for delete to authenticated
  using ((select auth.uid()) = blocker_id);

-- Jedna rozmowa na parę zaakceptowanych znajomych, niezależnie od kierunku zaproszenia.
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
  reason_code text not null check (reason_code in ('bullying', 'harassment', 'unsafe_contact', 'spam', 'other')),
  details text check (details is null or char_length(details) <= 1000),
  created_at timestamptz not null default now(),
  constraint chat_reports_not_self check (reporter_id <> reported_user_id)
);

alter table public.chat_reports enable row level security;
revoke all on public.chat_reports from public, anon, authenticated;
grant insert on public.chat_reports to authenticated;
-- Celowo brak SELECT/UPDATE/DELETE dla użytkowników. Dostęp moderatora wymaga osobnego,
-- audytowanego backendu i roli nadawanej poza user_metadata.

-- Funkcja prywatna: pozwala pisać tylko wtedy, gdy istnieje zaakceptowana relacja,
-- obie osoby mają zatwierdzony dostęp, należą do tej samej grupy wiekowej i nie ma blokady.
-- Kontrola odczytu historii: zaakceptowana znajomość i zatwierdzona zgodność grupy,
-- ale blokada nie odbiera dostępu do wcześniejszej historii ani do zgłoszenia.
create or replace function love_story_private.can_view_chat_with(p_other uuid)
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public, love_story_private
as $$
  select
    auth.uid() is not null
    and p_other is not null
    and auth.uid() <> p_other
    and exists (
      select 1 from public.friend_requests fr
      where fr.status = 'accepted'
        and (
          (fr.from_user = auth.uid() and fr.to_user = p_other)
          or (fr.from_user = p_other and fr.to_user = auth.uid())
        )
    )
    and exists (
      select 1
      from love_story_private.chat_access_eligibility mine
      join love_story_private.chat_access_eligibility peer on peer.user_id = p_other
      where mine.user_id = auth.uid()
        and mine.approved = true
        and mine.guardian_consent_confirmed = true
        and mine.age_band in ('13_15', '16_17')
        and peer.approved = true
        and peer.guardian_consent_confirmed = true
        and peer.age_band = mine.age_band
    );
$$;

-- Kontrola wysyłania/rozpoczynania rozmowy: dodatkowo żadna ze stron nie może blokować drugiej.
create or replace function love_story_private.can_chat_with(p_other uuid)
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public, love_story_private
as $$
  select love_story_private.can_view_chat_with(p_other)
    and not exists (
      select 1 from public.chat_blocks b
      where (b.blocker_id = auth.uid() and b.blocked_id = p_other)
         or (b.blocker_id = p_other and b.blocked_id = auth.uid())
    );
$$;

revoke all on function love_story_private.can_view_chat_with(uuid) from public, anon;
grant execute on function love_story_private.can_view_chat_with(uuid) to authenticated;

-- Pomocnicza kontrola raportu: umożliwia zgłoszenie także po zablokowaniu rozmówcy,
-- ale wyłącznie w rozmowie, której zgłaszający jest uczestnikiem.
create or replace function love_story_private.can_report_chat(
  p_conversation_id uuid,
  p_reported_user_id uuid,
  p_message_id uuid
)
returns boolean
language sql
stable
security definer
set search_path = pg_catalog, public, love_story_private
as $$
  select auth.uid() is not null
    and exists (
      select 1
      from public.chat_conversations c
      where c.id = p_conversation_id
        and (
          (c.user_low = auth.uid() and c.user_high = p_reported_user_id)
          or (c.user_high = auth.uid() and c.user_low = p_reported_user_id)
        )
    )
    and (
      p_message_id is null
      or exists (
        select 1
        from public.chat_messages m
        where m.id = p_message_id
          and m.conversation_id = p_conversation_id
          and m.sender_id = p_reported_user_id
      )
    );
$$;

revoke all on function love_story_private.can_chat_with(uuid) from public, anon;
revoke all on function love_story_private.can_report_chat(uuid, uuid, uuid) from public, anon;
grant execute on function love_story_private.can_chat_with(uuid) to authenticated;
grant execute on function love_story_private.can_report_chat(uuid, uuid, uuid) to authenticated;

create policy chat_conversations_read_participant
  on public.chat_conversations for select to authenticated
  using (
    ((select auth.uid()) = user_low and love_story_private.can_view_chat_with(user_high))
    or
    ((select auth.uid()) = user_high and love_story_private.can_view_chat_with(user_low))
  );

create policy chat_conversations_create_accepted_friends
  on public.chat_conversations for insert to authenticated
  with check (
    ((select auth.uid()) = user_low and love_story_private.can_chat_with(user_high))
    or
    ((select auth.uid()) = user_high and love_story_private.can_chat_with(user_low))
  );

create policy chat_messages_read_participant
  on public.chat_messages for select to authenticated
  using (
    exists (
      select 1
      from public.chat_conversations c
      where c.id = chat_messages.conversation_id
        and (
          (c.user_low = (select auth.uid()) and love_story_private.can_view_chat_with(c.user_high))
          or
          (c.user_high = (select auth.uid()) and love_story_private.can_view_chat_with(c.user_low))
        )
    )
  );

create policy chat_messages_send_as_self
  on public.chat_messages for insert to authenticated
  with check (
    sender_id = (select auth.uid())
    and exists (
      select 1
      from public.chat_conversations c
      where c.id = chat_messages.conversation_id
        and (
          (c.user_low = (select auth.uid()) and love_story_private.can_chat_with(c.user_high))
          or
          (c.user_high = (select auth.uid()) and love_story_private.can_chat_with(c.user_low))
        )
    )
  );

create policy chat_reports_submit_own
  on public.chat_reports for insert to authenticated
  with check (
    reporter_id = (select auth.uid())
    and love_story_private.can_report_chat(conversation_id, reported_user_id, message_id)
  );

-- Włącz Realtime dla nowych wiadomości. Nie modyfikujemy schematu realtime.
do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime')
     and not exists (
       select 1 from pg_publication_tables
       where pubname = 'supabase_realtime'
         and schemaname = 'public'
         and tablename = 'chat_messages'
     )
  then
    alter publication supabase_realtime add table public.chat_messages;
  end if;
end
$$;

comment on table public.chat_conversations is
  'LOVE Story Chat MVP. RLS restricts access to approved, age-matched accepted friends.';
comment on table public.chat_messages is
  'Text-only LOVE Story messages. No client updates/deletes or attachments in MVP.';
comment on table public.chat_reports is
  'Private reports. Client may submit but cannot read or modify reports.';
comment on table love_story_private.chat_access_eligibility is
  'Restricted eligibility records. Never expose through Data API or client writes.';

commit;

-- WAŻNE PO ODBIORZE:
-- 1. Sprawdzić ustawienia Data API: jawnie udostępnić wyłącznie wymagane public tables,
--    jeżeli projekt nie eksponuje nowych tabel automatycznie.
-- 2. Przetestować dwie konta testowe w tym samym wieku oraz trzecie konto nieuczestniczące.
-- 3. Sprawdzić odmowę dla braku akceptacji, braku zatwierdzenia, różnych grup wiekowych,
--    blokady w dowolnym kierunku, anon, podmiany sender_id i obcego conversation_id.
-- 4. Przejrzeć Security Advisor oraz testy RLS przed pilotem.
-- 5. Nie dodawać danych eligibility dla prawdziwych użytkowników bez zatwierdzonego
--    procesu weryfikacji wieku i zgody opiekuna.
