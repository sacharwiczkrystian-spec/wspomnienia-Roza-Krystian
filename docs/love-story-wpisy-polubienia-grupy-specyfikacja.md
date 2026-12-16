# LOVE Story — moduł Wpisy, Polubienia i Grupy
## Specyfikacja przygotowawcza (środowisko testowe)

Status: SPECYFIKACJA — nie jest wdrożeniem backendu ani zgodą na publiczne przetwarzanie danych.

## Cel
Moduł pozostaje częścią LOVE Story i korzysta ze wspólnej nawigacji. Dane społecznościowe mają jednak odrębną granicę bezpieczeństwa: osobny projekt backendowy lub wydzielona, nieeksponowana warstwa API, zatwierdzone role i polityki dostępu. Nie wolno zakładać, że istniejący projekt aplikacji nadaje się do przechowywania danych społecznościowych.

## Zakres MVP
- Tablica: tworzenie, odczyt i usuwanie własnych wpisów; edycja własnych wpisów może być dodana po testach.
- Reakcje: jedno polubienie na użytkownika i wpis; możliwość cofnięcia; licznik wyliczany z rekordów, nie zaufany z przeglądarki.
- Grupy: katalog zatwierdzonych grup, dołączenie, lista własnych grup i rezygnacja.
- Bez prywatnych wiadomości, dopasowań, publicznych profili, zdjęć i udostępniania danych kontaktowych w MVP.
- Start wyłącznie na fikcyjnych kontach i danych testowych.

## Model danych — propozycja do przeglądu
1. community_posts: id, author_id, body, status (pending/visible/hidden/removed), created_at, updated_at.
2. community_likes: post_id, user_id, created_at; unikalność (post_id, user_id).
3. community_groups: id, slug, title, description, visibility, status.
4. community_memberships: group_id, user_id, status, joined_at; unikalność (group_id, user_id).
5. community_reports: id, reporter_id, target_type, target_id, reason_code, details, status, created_at.
6. community_blocks: blocker_id, blocked_id, created_at; blokada musi być respektowana w każdym odczycie.
7. community_moderation_events: id, moderator_id, target_type, target_id, action, reason, created_at.

## Zasady dostępu i bezpieczeństwa
- RLS włączone dla każdej tabeli dostępnej przez API; brak polityki oznacza brak dostępu.
- Użytkownik może tworzyć wpis wyłącznie z własnym author_id; nie może zmieniać autora, statusu moderacji ani liczników.
- Wpisy widoczne publicznie dopiero po przejściu moderacji; statusu nie ustala klient.
- Polubienie może dotyczyć wyłącznie widocznego wpisu; unikalny indeks zapobiega wielokrotnym polubieniom.
- Członkostwo może zmieniać wyłącznie sam użytkownik lub uprawniony moderator; role moderatora przechowywane poza edytowalnym user_metadata.
- Zgłoszenia widzą wyłącznie uprawnieni moderatorzy i zgłaszający w ograniczonym zakresie; zgłaszany użytkownik nie widzi danych zgłaszającego.
- Blokady ograniczają widoczność treści i interakcje w obu kierunkach.
- Brak service_role w przeglądarce; brak sekretów w kodzie klienta.
- Moderatorzy: osobne konta, MFA, najmniejsze uprawnienia, dziennik działań i procedura eskalacji.
- Ograniczenia wiekowe i separacja grup wiekowych wymagają zatwierdzonego projektu ochrony małoletnich. Nie dopuszczać kontaktów dorosły–małoletni.
- Minimalizacja danych, retencja, usuwanie kont i treści oraz polityka prywatności muszą być zatwierdzone przed pilotem.

## Plan testów akceptacyjnych
1. Dwa konta testowe A i B: A tworzy wpis, B widzi go dopiero po zatwierdzeniu.
2. A i B mogą niezależnie polubić wpis; ponowne kliknięcie cofa własne polubienie; brak duplikatów.
3. A dołącza do grupy, widzi ją na liście; może opuścić grupę; B nie może zmieniać członkostwa A.
4. Próby podmiany author_id, user_id, statusu moderacji i cudzych rekordów kończą się odmową.
5. Użytkownik zablokowany nie może omijać blokady przez bezpośrednie zapytanie do API.
6. Zgłoszenie trafia do kolejki moderatora; akcja moderatora zostaje zapisana w audycie.
7. Testy anon, authenticated, moderator, usunięte konto, wygasła sesja i odświeżony JWT.
8. Testy RLS i przegląd advisorów przed jakimkolwiek pilotem.

## Bramka przed prawdziwymi użytkownikami
Wymagane: osobisty odbiór dorosłego administratora, przegląd prywatności i ochrony małoletnich, zatwierdzone procedury moderacji i eskalacji, testy bezpieczeństwa/RLS, plan reakcji na incydenty, polityka retencji i usuwania danych oraz potwierdzony budżet backendu. Do tego czasu pozostaje środowisko próbne z fikcyjnymi danymi.

## Stan obecny
Aktualny portal-probny.html ma lokalne, demonstracyjne wpisy, polubienia i dołączanie do grup. Nie zapisuje tych danych na serwerze i nie synchronizuje ich między użytkownikami. Niniejszy dokument tego nie zmienia. Nie wykonano migracji, nie utworzono tabel, nie włączono publicznego dostępu.
