# LOVE Story Chat — stan implementacji i odbiór

**Status: integracja i panel przygotowane w gałęzi roboczej. Wymagają migracji na środowisku testowym, review dorosłego administratora i testów. Nie są aktywne na produkcji.**

## Co zostało przygotowane

- `love-story-chat.html` — interfejs korzysta z istniejącego logowania Supabase, pobiera zaakceptowanych znajomych, otwiera rozmowę, pobiera i wysyła wiadomości do tabel backendowych oraz subskrybuje Realtime.
- `love-story-chat-service.js` — moduł klienta: status dostępu, zgłoszenie dostępu, znajomi, rozmowy, wiadomości, Realtime, blokowanie i zgłaszanie.
- `love-story-chat-admin.html` — panel admina: lista wniosków, zatwierdzanie/odrzucanie/cofanie dostępu i przydzielanie grupy 13–15 albo 16–17.
- `docs/love-story-chat-backend-review-only.sql` — podstawowe tabele czatu, RLS, blokady, zgłoszenia i publikacja Realtime.
- `docs/love-story-chat-access-admin-review-only.sql` — osobny szkic procesu zgód, RPC admina i dziennik audytowy.
- `docs/love-story-chat-rls-test-plan.md` — plan testów bezpieczeństwa.

## Jak działa docelowy przepływ

1. Zalogowany użytkownik wysyła wniosek przez RPC `chat_access_request`; status to `pending_approval`.
2. Administrator z istniejącego `public.admin_users` widzi wnioski przez `admin_list_chat_access_requests`.
3. Administrator weryfikuje zgodę opiekuna poza aplikacją, zgodnie z zatwierdzoną procedurą.
4. Administrator wybiera grupę wiekową i zatwierdza przez `admin_review_chat_access`. Zmiana grupy również przechodzi przez ten RPC i jest audytowana.
5. Odrzucenie lub cofnięcie ustawia `approved=false`, więc dalszy dostęp do czatu jest blokowany przez RLS.
6. Czat pokazuje tylko zaakceptowanych znajomych; backend wymaga zatwierdzenia obu stron i tej samej grupy wiekowej.
7. Blokada w dowolnym kierunku blokuje nowe wiadomości. Historia pozostaje dostępna uczestnikom, aby można było ją zgłosić.
8. Wiadomości są tekstowe, maks. 2000 znaków. Nie ma zdjęć ani załączników.

## Ważne ograniczenia bezpieczeństwa

- Panel nie nadaje sam sobie uprawnień. RPC sprawdza członkostwo w istniejącej tabeli `admin_users`.
- Nie dodawać adminów na podstawie `user_metadata`, pól profilu ani danych podanych przez użytkownika.
- Referencja zgody to wyłącznie minimalny kod wewnętrzny; nie przechowywać skanów, zdjęć dokumentów ani zbędnych danych opiekuna.
- Samo kliknięcie „Zatwierdź” nie weryfikuje faktycznej zgody. Administrator musi przeprowadzić odrębny, zatwierdzony proces weryfikacji.
- Nie używać klucza `service_role` w przeglądarce.
- Stare tabele `friend_messages` i `friend_requests` nie są modyfikowane przez te szkice. Interfejs nowego czatu czyta zaakceptowane relacje z `friend_requests`, a wiadomości zapisuje w nowych tabelach.
- Tabele czatu w `public` muszą być jawnie udostępnione przez Data API zgodnie z zasadą najmniejszych uprawnień; schemat `love_story_private` pozostaje nieeksponowany.
- Po migracji sprawdzić, czy `chat_messages` jest w publikacji `supabase_realtime` i czy Realtime egzekwuje SELECT/RLS.

## Co sprawdzono w istniejącej bazie

Projekt ma tabele `friend_requests`, `friend_messages`, `profiles`, `admin_users` i `staff_permissions`. Istnieją stare polityki RLS i funkcje SECURITY DEFINER; przed wdrożeniem administrator powinien przejrzeć ich definicje i role. Nie zmieniano tych istniejących obiektów.

## Kolejność wdrożenia — wyłącznie po review

1. Dorosły administrator przegląda obydwa pliki SQL, role `admin_users`, RLS, funkcje SECURITY DEFINER, Data API, Realtime, retencję i procedurę ochrony małoletnich.
2. Przygotować odizolowany projekt staging z danymi fikcyjnymi.
3. Uruchomić najpierw `love-story-chat-backend-review-only.sql`, następnie `love-story-chat-access-admin-review-only.sql` na staging.
4. Dodać wyłącznie zweryfikowane konta administratorów do `admin_users` przez zaufany proces.
5. Przeprowadzić wszystkie testy z planu RLS, w tym testy negatywne.
6. Sprawdzić Data API exposure i Realtime oraz wykonać test dwóch kont w tej samej grupie.
7. Dopiero po formalnym odbiorze i przeglądzie prywatności rozważyć kontrolowane wdrożenie produkcyjne.

## Czego nie wykonano

- Nie uruchomiono żadnej migracji w Supabase.
- Nie utworzono tabel w produkcyjnej bazie ani nie zmieniono istniejących polityk.
- Nie aktywowano żadnych kont ani nie nadano nikomu grupy wiekowej.
- Nie przeprowadzono testów integracyjnych z prawdziwymi kontami ani testów RLS na staging.
- Nie wdrożono strony na hosting produkcyjny.

**Wniosek:** kod integracji i panelu jest przygotowany jako propozycja do przeglądu, ale nie jest jeszcze działającym produkcyjnym komunikatorem.
