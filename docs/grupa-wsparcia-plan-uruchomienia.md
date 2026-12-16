# Grupa Wsparcia LOVE Story — plan przygotowania do uruchomienia

**Status: przygotowanie — rejestracja i dostęp uczestników pozostają wyłączone.**  
Ten dokument jest specyfikacją do przeglądu przez dorosłego administratora, specjalistę ds. ochrony danych oraz prawnika. Nie stanowi potwierdzenia, że platforma jest gotowa do przyjmowania uczestników.

## 1. Zakres pierwszej wersji

Pierwsza wersja powinna być celowo ograniczona:
- oddzielna usługa i oddzielny system kont, niezależne od głównego LOVE Story;
- zamknięte grupy tematyczne z dostępem zatwierdzanym przez moderatora;
- publikowanie krótkich wiadomości tekstowych w grupie;
- zgłaszanie treści i blokowanie kontaktu;
- panel moderatora z kolejką zgłoszeń i rejestrem działań;
- brak prywatnych wiadomości między uczestnikami w pierwszym wydaniu;
- brak publicznych profili, wyszukiwarki uczestników, lokalizacji, zdjęć i załączników w pierwszym wydaniu.

Nie wolno uruchamiać rejestracji, logowania ani zapisu na grupy przed zakończeniem przeglądu bezpieczeństwa i zatwierdzeniem przez dorosłego administratora.

## 2. Grupy wiekowe i separacja

Proponowany podział: 13–15, 16–17 oraz 18+. Konta niepełnoletnich muszą być odseparowane od przestrzeni dorosłych. Nie może być prywatnego kontaktu dorosły–osoba niepełnoletnia. Samo oświadczenie wieku nie jest wystarczającym zabezpieczeniem — sposób potwierdzania wieku i ewentualnej zgody opiekuna wymaga oceny prawnej oraz minimalizacji danych.

Grupy tematyczne mogą dotyczyć np. stresu, samotności, trudności rodzinnych lub życia z chorobą. Nie należy wymagać podawania diagnozy ani dokumentacji medycznej.

## 3. Zasady społeczności

- Szacunek, brak wyśmiewania, nękania, gróźb i dyskryminacji.
- Nie publikujemy danych kontaktowych, adresów, nazw szkół, lokalizacji ani danych innych osób.
- Nie udzielamy diagnoz, nie zalecamy odstawiania leków ani nie przedstawiamy porad uczestników jako leczenia.
- Nie prosimy innych o zdjęcia, sekrety, pieniądze ani przenoszenie rozmowy do prywatnych kanałów.
- Moderator może ukryć treść, ograniczyć konto lub przekazać sprawę odpowiedzialnemu dorosłemu zgodnie z procedurą.
- Poufność ma granice: przy zagrożeniu bezpieczeństwa moderatorzy muszą działać zgodnie z zatwierdzoną procedurą.

## 4. Moderacja i bezpieczeństwo

Przed startem należy wyznaczyć dorosłego administratora odpowiedzialnego za usługę oraz co najmniej dwóch przeszkolonych dorosłych moderatorów, ustalić dyżury i zastępstwa. Moderatorzy nie mogą obiecywać całodobowego monitoringu ani tajemnicy w sytuacji zagrożenia.

Wymagane funkcje:
- zgłoszenie wpisu i konta z kategorią oraz krótkim opisem;
- natychmiastowe ukrycie zgłoszonej treści do oceny w uzasadnionych przypadkach;
- blokowanie kontaktu i ograniczanie konta;
- dziennik działań moderatorów z datą, powodem i osobą podejmującą decyzję;
- procedura eskalacji do dorosłego administratora;
- procedura kryzysowa: jasny komunikat, że platforma nie jest służbą ratunkową; w bezpośrednim zagrożeniu w Polsce należy dzwonić pod 112. Moderatorzy postępują według zatwierdzonej procedury i nie prowadzą samodzielnie terapii.

## 5. Prywatność i dane

Przed wdrożeniem trzeba:
- określić administratora danych, cele, podstawy prawne i okresy przechowywania;
- przeprowadzić ocenę ryzyka, a w razie potrzeby ocenę skutków dla ochrony danych (DPIA);
- przygotować politykę prywatności, regulamin, informację dla opiekunów i procedurę realizacji praw osób;
- zbierać tylko niezbędne dane; nie zbierać diagnoz, historii leczenia ani dokumentów medycznych;
- określić retencję, usuwanie kont, kopie zapasowe i obsługę incydentów;
- ograniczyć dostęp do danych według ról, wymusić MFA dla moderatorów i administratorów, stosować szyfrowanie transmisji, bezpieczne sesje, limity prób logowania i audyt dostępu;
- nie używać treści rozmów do reklam, profilowania ani trenowania modeli.

Nie wolno traktować zwykłego checkboxa jako automatycznego rozwiązania wszystkich wymogów dotyczących danych osób niepełnoletnich lub danych o zdrowiu. Wymagane jest sprawdzenie prawne i privacy review.

## 6. Proponowana architektura

- Oddzielny projekt/baza Supabase dla Grupy Wsparcia, nie współdzielący tabel kont ani sesji z głównym LOVE Story.
- Role: participant, moderator, administrator; nadawanie ról wyłącznie po stronie serwera.
- RLS na każdej tabeli; uczestnik widzi tylko zatwierdzone grupy, do których został przypisany.
- Tabele minimalnego zakresu: profiles (pseudonim i przedział wieku), groups, memberships, posts, reports, moderation_actions, policy_acceptances.
- Nie przechowywać w profilu diagnoz ani opisów zdrowotnych.
- Brak publicznego endpointu do przeglądania list uczestników.
- Sekrety wyłącznie w zmiennych środowiskowych serwera; nigdy w kodzie przeglądarki ani repozytorium.
- Testy dostępu obejmujące próby odczytu danych innych grup i obejścia ról.

## 7. Etapy i kryteria odbioru

1. **Odpowiedzialność:** wskazany dorosły administrator, właściciel danych i zespół moderacji.
2. **Przegląd prawny i prywatności:** zatwierdzone regulaminy, polityki, podstawa prawna, retencja, zgody i ocena ryzyka.
3. **Projekt techniczny:** oddzielny backend, model ról, RLS, logowanie i audyt.
4. **Testy bezpieczeństwa:** testy izolacji grup wiekowych, uprawnień, zgłoszeń, usuwania danych i incydentów.
5. **Pilotaż zamknięty:** tylko po pisemnym zatwierdzeniu przez dorosłego administratora i odpowiedzialnych specjalistów, z ograniczoną liczbą zaproszonych osób i aktywną moderacją.
6. **Decyzja o starcie:** jawna akceptacja ryzyka, gotowości moderatorów i procedur. Dopiero wtedy można włączyć rejestrację.

## 8. Aktualny stan

Strona `grupa-wsparcia.html` jest wyłącznie stroną informacyjną z wyłączonym panelem logowania. Nie ma uruchomionych kont, grup ani dostępu uczestników. Ten stan ma pozostać bez zmian do czasu spełnienia kryteriów powyżej.
