# LOVE Story Chat — pakiet przygotowania wdrożenia (review-only)

**Stan: NO-GO dla produkcyjnego wdrożenia.**  
**Ten dokument nie uruchamia migracji, nie zmienia bazy i nie stanowi zgody na wdrożenie.**  
Branch: `portal-probny-konta` · PR: #24 (Draft)

## 1. Stan potwierdzony w projekcie

Ostatnia kontrola live projektu Supabase `khggputlakhupiypybic` potwierdziła:

- Projekt działa (ACTIVE_HEALTHY), PostgreSQL 17.6.
- Istnieją tabele portalu `friend_requests`, `profiles` i `admin_users`.
- Nie ma jeszcze tabel LOVE Story Chat: `chat_access_requests`, `chat_conversations`, `chat_messages`, `chat_blocks`, `chat_reports`, ani tabel kwalifikacji/audytu w `love_story_private`.
- Nie ma wdrożonej migracji LOVE Story Chat.
- Istniejące polityki i funkcje portalu nie zostały zmienione.
- Security Advisor nadal raportuje: 5 tabel RLS bez polityk, 10 funkcji SECURITY DEFINER dostępnych dla anon, 15 dostępnych dla authenticated oraz wyłączoną ochronę przed wyciekłymi hasłami. To są wyniki całego projektu, nie dowód, że każda z tych funkcji jest podatna. Wymagają osobnego przeglądu per funkcja/tabela.

## 2. Pliki źródłowe

- Migracja-kandydat, wyłącznie do review: `docs/love-story-chat-consolidated-review-only.sql`.
- Przegląd migracji: `docs/love-story-chat-consolidated-migration-review.md`.
- Testy RLS: `docs/love-story-chat-rls-test-plan.md`.
- Interfejs czatu: `love-story-chat.html`.
- Moduł Supabase klienta: `love-story-chat-service.js`.
- Panel administratora: `love-story-chat-admin.html`.

## 3. Blokady przed wdrożeniem

### P0 — wymagane przed jakimkolwiek pilotem

1. **Niezależna weryfikacja wieku i zgody opiekuna.** Pole `p_consent_verified` i checkbox w panelu są wyłącznie oświadczeniem administratora. Nie dowodzą same w sobie, że zgoda została faktycznie zweryfikowana. Musi istnieć osobny, zatwierdzony proces weryfikacji, z minimalizacją danych i audytem. Nie przechowywać skanów dokumentów ani pełnych danych opiekuna w tabelach czatu.
2. **Moderacja zgłoszeń.** Klient może zapisać zgłoszenie, ale nie ma gotowego, przetestowanego procesu obsługi, kolejki moderatorów, SLA ani procedury eskalacji. Sam komunikat w interfejsie informuje, że obsługa moderatora nie jest skonfigurowana. Nie uruchamiać rozmów między użytkownikami, dopóki ten proces nie działa.
3. **Testy izolowane.** Plan testów 1–44 nie został wykonany. Wymagane są fikcyjne konta i odizolowane środowisko testowe. Nie testować negatywnych przypadków na prawdziwych kontach użytkowników.
4. **Przegląd RLS/grantów i funkcji SECURITY DEFINER.** Każda nowa funkcja musi mieć sprawdzony właściciel, stały `search_path`, jawne minimalne EXECUTE grants i testy odmowy. Dla każdej tabeli trzeba sprawdzić wszystkie istniejące polityki, ponieważ polityki permissive łączą się przez OR.
5. **Kopie zapasowe i plan odtworzenia.** Administrator musi potwierdzić aktualną kopię zapasową, możliwość odtworzenia oraz okno wdrożeniowe.
6. **Przegląd prywatności i retencji.** Określić retencję wiadomości i zgłoszeń, usuwanie konta, dostęp moderatorów, obsługę żądań użytkowników i informację dla opiekunów/użytkowników.

### P1 — wymagane przed odbiorem technicznym

1. Sprawdzić, czy Data API nie wystawia schematu `love_story_private`; dostęp do jego tabel ma pozostać niedostępny z klienta.
2. Potwierdzić, że `supabase_realtime` zawiera wyłącznie potrzebną tabelę `public.chat_messages` i że subskrypcje są filtrowane przez RLS.
3. Sprawdzić ograniczenia kolumnowe `friend_requests`. Obecna polityka odbiorcy ogranicza przejście statusu pending → accepted/declined, ale nie ogranicza sama z siebie zestawu kolumn, które można aktualizować. Osobny hardening wymaga sprawdzenia zależności innych ekranów portalu i nie jest częścią tej migracji.
4. Sprawdzić istniejące obiekty o nazwach `chat_*` bez polegania na `CREATE TABLE IF NOT EXISTS`: ta instrukcja nie naprawia ani nie potwierdza zgodności już istniejącej tabeli.
5. Wykonać test dwóch równoczesnych prób utworzenia tej samej rozmowy oraz sprawdzić zachowanie klienta przy błędzie sieci/Realtime.
6. Dodać i sprawdzić link z głównego portalu do czatu dopiero po ustaleniu właściwego punktu wejścia; nie został dotąd dodany.

## 4. Ważne ograniczenia funkcjonalne

- Zgłoszenie jest zapisywane, ale brak gotowego procesu moderacji. Nie przedstawiać tego jako działającego systemu bezpieczeństwa.
- Panel administratora zarządza wnioskami o dostęp; nie jest panelem moderacji zgłoszeń.
- Samo konto w `admin_users` musi należeć wyłącznie do zaufanego, uprawnionego administratora. Nie wolno nadawać tej roli przez dane edytowalne przez użytkownika.
- Weryfikacja zgody opiekuna nie może polegać na checkboxie rejestracji użytkownika ani na samym checkboxie operatora.
- W MVP nie ma załączników ani zdjęć w czacie.
- Nie wykonywać zbiorczego REVOKE dla wszystkich istniejących funkcji SECURITY DEFINER. Najpierw sprawdzić definicje, ACL, wywołania, właścicieli i zależności.

## 5. Bezpieczna kolejność wdrożenia — dla uprawnionego administratora

1. Zatrzymać zmiany w branchu i przypiąć konkretny SHA PR do review.
2. Zweryfikować kopię zapasową i możliwość odtworzenia.
3. Przeczytać cały SQL kandydata i porównać go z aktualnym katalogiem bazy.
4. Potwierdzić proces zgody opiekuna, moderatorów, retencji i usuwania danych.
5. Uruchomić migrację najpierw w odizolowanym środowisku testowym (z fikcyjnymi kontami), nie na produkcji.
6. Wykonać wszystkie testy RLS 1–44 oraz testy integracyjne interfejsu, logowania, Realtime i błędów.
7. Uruchomić Security Advisor i przeanalizować każde nowe ostrzeżenie.
8. Dopiero po pisemnym zatwierdzeniu przez uprawnionego administratora przygotować osobne okno produkcyjne i plan wycofania.
9. Po wdrożeniu sprawdzić katalog obiektów, polityki, grants, publikację Realtime i logi. Nie aktywować użytkowników, dopóki testy negatywne nie przejdą.

**Nie ma środowiska staging w projekcie opisanym w dotychczasowym przeglądzie.** Jeśli nadal istnieje wyłącznie produkcja, najpierw należy utworzyć odizolowany projekt testowy. Nie zastępować go testami na żywych kontach.

## 6. Plan wycofania (rollback)

Nie zakładać, że rollback oznacza natychmiastowe `DROP TABLE ... CASCADE`.

1. Zatrzymać dostęp do nowego interfejsu i wyłączyć link/feature flag, jeśli został opublikowany.
2. Zablokować nowe operacje czatu po stronie serwera; nie polegać wyłącznie na ukryciu przycisku w przeglądarce.
3. Zachować logi i dane potrzebne do bezpiecznej analizy incydentu, zgodnie z ustaloną retencją.
4. Przywracać bazę z kopii tylko po ocenie wpływu na pozostałe funkcje portalu i po potwierdzeniu zakresu utraty danych.
5. Usuwanie nowych tabel/funkcji wykonać dopiero na podstawie osobnego, sprawdzonego skryptu rollback z listą zależności. Nie usuwać ani nie modyfikować istniejących `friend_requests`, `friend_messages`, `profiles`, `admin_users` ani niezwiązanych funkcji.
6. Po wycofaniu sprawdzić, czy stare funkcje portalu działają i czy żaden nowy endpoint nie pozostał dostępny.

## 7. Kontrole SQL tylko do odczytu po wdrożeniu

Poniższe zapytania są diagnostyczne. Nie zmieniają danych ani schematu:

```sql
-- Obecność obiektów czatu
select table_schema, table_name
from information_schema.tables
where table_schema in ('public', 'love_story_private')
  and table_name in (
    'chat_access_requests', 'chat_conversations', 'chat_messages',
    'chat_blocks', 'chat_reports',
    'chat_access_eligibility', 'chat_access_audit'
  )
order by table_schema, table_name;

-- RLS i liczba polityk
select n.nspname as schema_name, c.relname as table_name,
       c.relrowsecurity as rls_enabled,
       count(p.policyname) as policy_count
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
left join pg_policies p
  on p.schemaname = n.nspname and p.tablename = c.relname
where n.nspname in ('public', 'love_story_private')
  and c.relname like 'chat_%'
group by n.nspname, c.relname, c.relrowsecurity
order by 1, 2;

-- Funkcje i ich tryb bezpieczeństwa
select n.nspname as schema_name, p.proname as function_name,
       pg_get_function_identity_arguments(p.oid) as arguments,
       p.prosecdef as security_definer,
       p.proconfig as function_settings
from pg_proc p
join pg_namespace n on n.oid = p.pronamespace
where n.nspname in ('public', 'love_story_private')
  and (p.proname like '%chat%' or p.proname like '%admin_review_chat%')
order by 1, 2;
```

## 8. Kryterium GO

Wdrożenie może otrzymać status GO dopiero wtedy, gdy wszystkie punkty P0 i P1 są zamknięte, testy negatywne przechodzą, obsługa zgłoszeń działa, kopia zapasowa została potwierdzona, a uprawniony administrator zatwierdził konkretny commit i konkretny skrypt.

Do tego czasu status pozostaje **NO-GO — przygotowane do dalszego review, niegotowe do produkcji**.

## 9. Dokumentacja Supabase

- [Securing your API — grants i RLS](https://supabase.com/docs/guides/api/securing-your-api)
- [Postgres Row Level Security](https://supabase.com/docs/guides/database/postgres/row-level-security)
- [Realtime — Postgres Changes](https://supabase.com/docs/guides/realtime/postgres-changes)
- [Database backups](https://supabase.com/docs/guides/platform/backups)
