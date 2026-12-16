# LOVE Story Chat — przygotowanie MVP

**Status: kod przygotowany do przeglądu. Nie jest wdrożony i nie działa jeszcze jako prawdziwy komunikator.**

## Co sprawdziłem w istniejącej bazie

W projekcie Supabase `khggputlakhupiypybic` istnieją już:
- `public.friend_requests` z kolumnami `id, from_user, to_user, status` i statusem `accepted`;
- `public.friend_messages` z wiadomościami powiązanymi z `request_id`;
- polityki RLS dla uczestników zaakceptowanych zaproszeń.

Nie zmieniałem tych tabel ani istniejących polityk. Stare `friend_messages` nie mają w sprawdzonych politykach kontroli blokad ani zgodności grup wiekowych, dlatego nowy moduł ma osobne tabele.

## Pliki

- `docs/love-story-chat-backend-review-only.sql` — szkic migracji do przeglądu; nie został uruchomiony.
- `love-story-chat-service.js` — funkcje klienta do listy zaakceptowanych kontaktów, tworzenia rozmowy, pobierania i wysyłania tekstu, Realtime, blokowania i zgłaszania.
- `love-story-chat.html` — nadal wyłącznie demonstracja z przykładowymi kontaktami i wiadomościami; nie importuje jeszcze klienta powyżej.

## Zasady bezpieczeństwa zaprojektowane w szkicu

- Nowe rozmowy są możliwe tylko dla zaakceptowanej relacji w `friend_requests`.
- Dostęp jest domyślnie zamknięty: obie osoby muszą mieć zatwierdzony rekord w nieeksponowanym schemacie `love_story_private`.
- Zatwierdzenie wymaga potwierdzonej grupy wiekowej (13–15 albo 16–17), zatwierdzenia oraz potwierdzonej zgody opiekuna.
- Rozmówcy muszą należeć do tej samej grupy wiekowej; osoby dorosłe nie są dopuszczane do tego MVP.
- Blokada w dowolnym kierunku zamyka możliwość rozpoczęcia rozmowy i wysyłania nowych wiadomości; uczestnicy zachowują dostęp do historii istniejącej rozmowy, aby mogli ją przejrzeć i zgłosić.
- Tylko tekst, maksymalnie 2000 znaków; bez zdjęć i załączników.
- Zgłoszenia można wysłać, ale klient nie może ich odczytywać ani modyfikować.
- Brak funkcji UPDATE/DELETE wiadomości w MVP; retencja i usuwanie kont wymagają osobnego zatwierdzonego procesu.
- Żadnego `service_role` w przeglądarce; klient używa istniejącego klienta Supabase z publishable key.

## Co musi się wydarzyć przed prawdziwym uruchomieniem

1. Dorosły administrator przegląda SQL, istniejące relacje znajomości, ochronę małoletnich, prywatność, retencję i procedurę zgłoszeń.
2. Administrator zatwierdza sposób weryfikacji wieku i zgody opiekuna; nie wolno ufać danym wpisanym samodzielnie w profilu ani `user_metadata`.
3. Migracja jest najpierw testowana na odizolowanym środowisku testowym, nie na bazie produkcyjnej.
4. Testy RLS obejmują dwa konta uprawnione, konto niepowiązane, brak akceptacji, różne grupy wiekowe, brak zatwierdzenia, blokady w obu kierunkach, próby podszywania się i anon.
5. Administrator sprawdza Security Advisor, Data API exposure oraz Realtime publication.
6. Dopiero po odbiorze można podłączyć `love-story-chat-service.js` do interfejsu i wykonać kontrolowane wdrożenie.

## Ręcznie sprawdzone ograniczenia Supabase

- Nowe tabele w schemacie `public` mogą nie być automatycznie eksponowane przez Data API — trzeba sprawdzić ustawienia projektu i wystawić tylko wymagane tabele.
- Realtime korzysta z Postgres Changes na `public.chat_messages`; publikacja jest dodawana w szkicu migracji, a SELECT nadal podlega RLS.
- Nie tworzyć ani nie modyfikować obiektów w schemacie `realtime`; Supabase zablokował takie zmiany. Polityki RLS na `realtime.messages` pozostają osobnym mechanizmem dla Broadcast, którego ten MVP nie używa.

## Czego nie zrobiono

Nie uruchomiono SQL, nie dodano tabel do Supabase, nie zmieniono RLS, nie dodano danych uprawnień, nie podłączono interfejsu do prawdziwych wiadomości i nie wdrożono strony na produkcję.

## Zachowanie po blokadzie

- `can_chat_with` sprawdza uprawnienia do rozpoczęcia rozmowy i wysyłania wiadomości; blokada z dowolnej strony odmawia.
- `can_view_chat_with` sprawdza uprawnienia do odczytu historii; nie ignoruje istniejącej blokady.
- Blokada nie usuwa automatycznie historii ani zgłoszeń. Polityka retencji i usuwania danych wymaga osobnego procesu.
