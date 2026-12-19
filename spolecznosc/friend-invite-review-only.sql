-- LOVE Story — prywatne kody zaproszeń do znajomych
-- REVIEW ONLY. NIE URUCHAMIAĆ na produkcji.
-- Wymaga niezależnego review dorosłego administratora, przeglądu prywatności
-- i testów na odizolowanym staging z fikcyjnymi kontami.
--
-- Założenia zweryfikowane w istniejących szkicach:
-- public.friend_requests(from_user uuid, to_user uuid, status text)
-- love_story_private.chat_access_eligibility(user_id, age_band, approved,
-- guardian_consent_confirmed)
--
-- Nie udostępnia wyszukiwarki profili. Kod przekazuje się poza publiczną stroną.
-- Funkcje nie pokazują nicku, imienia ani profilu osoby, która użyła kodu.

begin;

create table if not exists love_story_private.friend_invite_codes (
  code text primary key,
  issuer_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  expires_at timestamptz not null default (now() + interval '24 hours'),
  redeemed_by uuid references auth.users(id) on delete set null,
  redeemed_at timestamptz,
  constraint friend_invite_code_format check (code ~ '^[a-f0-9]{64}$'),
  constraint friend_invite_expiry check (expires_at > created_at)
);

create index if not exists friend_invite_codes_issuer_active_idx
  on love_story_private.friend_invite_codes (issuer_id, expires_at)
  where redeemed_at is null;

create table if not exists love_story_private.friend_invite_attempts (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  attempted_at timestamptz not null default now()
);

create index if not exists friend_invite_attempts_user_time_idx
  on love_story_private.friend_invite_attempts (user_id, attempted_at desc);

alter table love_story_private.friend_invite_codes enable row level security;
alter table love_story_private.friend_invite_attempts enable row level security;
revoke all on love_story_private.friend_invite_codes from public, anon, authenticated;
revoke all on love_story_private.friend_invite_attempts from public, anon, authenticated;

-- Tworzy silny, jednorazowy kod 256-bitowy. Maksymalnie 5 aktywnych kodów.
create or replace function public.friend_invite_create()
returns text
language plpgsql
security definer
set search_path = pg_catalog, public, auth, love_story_private
as $$
declare
  v_user uuid := auth.uid();
  v_band text;
  v_code text;
  v_active_count integer;
begin
  if v_user is null then raise exception 'authentication required'; end if;

  select e.age_band into v_band
  from love_story_private.chat_access_eligibility e
  where e.user_id = v_user
    and e.approved = true
    and e.guardian_consent_confirmed = true
    and e.age_band in ('13_15','16_17');

  if v_band is null then raise exception 'account not eligible'; end if;

  select count(*) into v_active_count
  from love_story_private.friend_invite_codes c
  where c.issuer_id = v_user
    and c.redeemed_at is null
    and c.expires_at > now();

  if v_active_count >= 5 then raise exception 'active invite limit reached'; end if;

  -- gen_random_uuid() jest użyte dwa razy, aby uzyskać 256 bitów losowości.
  v_code := replace(gen_random_uuid()::text || gen_random_uuid()::text, '-', '');

  insert into love_story_private.friend_invite_codes(code, issuer_id)
  values (v_code, v_user);

  return v_code;
end;
$$;

-- Zużywa kod i tworzy zwykłe zaproszenie friend_requests.
-- Limit prób: 10 na konto w godzinę. Odpowiedź dla nieprawidłowego kodu
-- nie rozróżnia kodu nieistniejącego, zużytego, wygasłego ani limitu prób.
create or replace function public.friend_invite_redeem(p_code text)
returns text
language plpgsql
security definer
set search_path = pg_catalog, public, auth, love_story_private
as $$
declare
  v_user uuid := auth.uid();
  v_invite love_story_private.friend_invite_codes%rowtype;
  v_my_band text;
  v_peer_band text;
  v_attempts integer;
begin
  if v_user is null then raise exception 'authentication required'; end if;

  insert into love_story_private.friend_invite_attempts(user_id)
  values (v_user);

  select count(*) into v_attempts
  from love_story_private.friend_invite_attempts a
  where a.user_id = v_user
    and a.attempted_at > now() - interval '1 hour';

  if v_attempts > 10 then return 'invalid_or_rate_limited'; end if;

  if p_code is null or p_code !~ '^[a-f0-9]{64}$' then
    return 'invalid_or_rate_limited';
  end if;

  select * into v_invite
  from love_story_private.friend_invite_codes c
  where c.code = p_code
  for update;

  if not found
     or v_invite.redeemed_at is not null
     or v_invite.expires_at <= now()
     or v_invite.issuer_id = v_user then
    return 'invalid_or_rate_limited';
  end if;

  select e.age_band into v_my_band
  from love_story_private.chat_access_eligibility e
  where e.user_id = v_user
    and e.approved = true
    and e.guardian_consent_confirmed = true
    and e.age_band in ('13_15','16_17');

  select e.age_band into v_peer_band
  from love_story_private.chat_access_eligibility e
  where e.user_id = v_invite.issuer_id
    and e.approved = true
    and e.guardian_consent_confirmed = true
    and e.age_band in ('13_15','16_17');

  if v_my_band is null or v_peer_band is null or v_my_band <> v_peer_band then
    return 'invalid_or_rate_limited';
  end if;

  if exists (
    select 1 from public.chat_blocks b
    where (b.blocker_id = v_user and b.blocked_id = v_invite.issuer_id)
       or (b.blocker_id = v_invite.issuer_id and b.blocked_id = v_user)
  ) then
    return 'invalid_or_rate_limited';
  end if;

  if exists (
    select 1 from public.friend_requests fr
    where fr.status in ('pending','accepted')
      and (
        (fr.from_user = v_user and fr.to_user = v_invite.issuer_id)
        or (fr.from_user = v_invite.issuer_id and fr.to_user = v_user)
      )
  ) then
    return 'already_connected';
  end if;

  insert into public.friend_requests(from_user, to_user, status)
  values (v_user, v_invite.issuer_id, 'pending');

  update love_story_private.friend_invite_codes
  set redeemed_by = v_user, redeemed_at = now()
  where code = p_code;

  return 'request_sent';
end;
$$;

revoke all on function public.friend_invite_create() from public, anon;
revoke all on function public.friend_invite_redeem(text) from public, anon;
grant execute on function public.friend_invite_create() to authenticated;
grant execute on function public.friend_invite_redeem(text) to authenticated;

commit;

-- PRZED EWENTUALNYM WDROŻENIEM:
-- 1. Zweryfikować schemat friend_requests i istniejące unikalne ograniczenia.
-- 2. Sprawdzić dostęp do chat_blocks i tabele eligibility na staging.
-- 3. Dodać testy współbieżnego użycia jednego kodu; tylko jedno zużycie ma się udać.
-- 4. Przetestować anon, brak zgody, brak zatwierdzenia, różne grupy wiekowe,
--    blokadę w dowolnym kierunku, własny kod, kod wygasły i 11. próbę w godzinę.
-- 5. Zaplanować okresowe usuwanie wygasłych kodów i starych prób.
-- 6. Sprawdzić, czy brak unikalnego ograniczenia friend_requests pozwala na race condition.
-- 7. Przejrzeć procedurę zgód, retencję, zgłoszenia i moderację.
-- 8. Nie uruchamiać na produkcji bez niezależnej akceptacji dorosłego administratora.
