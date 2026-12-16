# Grupa Wsparcia LOVE Story — pakiet wdrożeniowy i lista odbiorowa

**Status: dokument przygotowawczy. Nie uruchamia usługi i nie upoważnia do przyjmowania uczestników.**

Ten pakiet porządkuje prace techniczne i organizacyjne. Musi zostać zatwierdzony przez dorosłego administratora projektu oraz właściwych specjalistów ds. ochrony dzieci, prywatności i prawa. Nie jest opinią prawną ani audytem bezpieczeństwa.

## A. Decyzje, które musi podjąć dorosły administrator

- [ ] Imię i nazwisko administratora odpowiedzialnego za usługę oraz dane kontaktowe służbowe.
- [ ] Podmiot będący administratorem danych i osoba odpowiedzialna za ochronę danych.
- [ ] Zespół co najmniej dwóch dorosłych moderatorów, zastępstwa i godziny dyżurów.
- [ ] Zatwierdzony regulamin, polityka prywatności, zasady retencji i procedura usuwania danych.
- [ ] Ocena prawna obsługi osób 13–17 lat, w tym podstawy przetwarzania danych i wymaganych zgód.
- [ ] Ocena, czy potrzebna jest DPIA; ze względu na potencjalne dane szczególnej kategorii należy wykonać formalną analizę przed wdrożeniem.
- [ ] Zatwierdzona procedura reagowania na zagrożenie uczestnika, nadużycia, grooming, nękanie i incydent danych.
- [ ] Pisemna decyzja o dopuszczeniu ograniczonego pilotażu po odbiorze technicznym.

Nie wpisywać danych osobowych opiekuna, moderatorów ani uczestników do publicznego repozytorium.

## B. Minimalny zakres pierwszego wydania

- Oddzielny projekt backendowy i osobny system uwierzytelniania.
- Pseudonim zamiast publicznego imienia i nazwiska.
- Trzy odseparowane obszary: 13–15, 16–17 oraz 18+; żadnych wspólnych kanałów ani prywatnych kontaktów między osobami dorosłymi i niepełnoletnimi.
- Dołączanie do grup wyłącznie po zatwierdzeniu przez moderatora.
- Wyłącznie tekstowe wpisy w moderowanych grupach.
- Zgłoszenie wpisu i konta, blokowanie, ukrywanie treści oraz rejestr działań moderatora.
- Brak wiadomości prywatnych, zdjęć, plików, lokalizacji, wyszukiwarki osób i publicznych profili.
- Jasny komunikat, że usługa nie jest pomocą ratunkową, psychoterapią ani poradą medyczną.

## C. Proponowany model danych — do przeglądu, nie do automatycznego wdrożenia

| Tabela | Minimalne pola | Zasada dostępu |
|---|---|---|
| profiles | user_id, pseudonym, age_band, status, created_at | użytkownik widzi wyłącznie własny profil; moderator tylko w zakresie niezbędnym |
| groups | id, age_band, topic, status | widoczne wyłącznie grupy właściwego przedziału wieku |
| memberships | group_id, user_id, status, reviewed_by, reviewed_at | użytkownik widzi własne członkostwa; moderator zarządza przypisaniami |
| posts | id, group_id, author_id, body, status, created_at | tylko zatwierdzeni członkowie danej grupy |
| reports | id, reporter_id, target_type, target_id, reason, status, created_at | zgłaszający widzi własne zgłoszenia; uprawnieni moderatorzy widzą kolejkę |
| moderation_actions | id, moderator_id, target_type, target_id, action, reason, created_at | dostęp wyłącznie upoważnionym moderatorom i administratorowi |
| policy_acceptances | user_id, policy_version, accepted_at | minimalny zapis potwierdzenia aktualnej wersji dokumentu |

Nie dodawać pól na diagnozę, historię leczenia, leki, dokumentację medyczną ani opis kryzysu. Treść wpisów może ujawniać wrażliwe informacje nawet wtedy, gdy formularz o nie nie pyta — dlatego potrzebne są ograniczenia, retencja i kontrola dostępu.

## D. Wymagania bezpieczeństwa backendu

- RLS włączone na każdej tabeli dostępnej przez API; brak polityk typu „wszyscy zalogowani mogą czytać”.
- Role i uprawnienia nadawane wyłącznie po stronie serwera; użytkownik nie może sam zmienić roli ani przedziału wieku.
- Weryfikacja członkostwa i przedziału wieku po stronie serwera przy każdym odczycie i zapisie.
- Ochrona przed masowym odczytem, zgadywaniem identyfikatorów, spamem i nadużyciem endpointów.
- MFA dla moderatorów i administratorów, silne uwierzytelnianie, ograniczone sesje i bezpieczne odzyskiwanie kont.
- Sekrety wyłącznie po stronie serwera; nigdy w kodzie klienta, repozytorium ani logach.
- Szyfrowanie transmisji, kopie zapasowe, monitoring dostępu i procedura naruszeń.
- Retencja wpisów i zgłoszeń określona przed startem; usuwanie i eksport danych przetestowane.
- Brak reklam, profilowania oraz wykorzystywania treści rozmów do trenowania modeli.

## E. Testy odbiorowe — wszystkie muszą przejść

- [ ] Konto z grupy 13–15 nie może odczytać ani znaleźć grupy 16–17 lub 18+.
- [ ] Konto 16–17 nie może odczytać ani znaleźć grupy 13–15 lub 18+.
- [ ] Konto 18+ nie może odczytać ani znaleźć grup niepełnoletnich.
- [ ] Zmiana identyfikatora grupy, wpisu lub użytkownika w żądaniu nie omija uprawnień.
- [ ] Uczestnik nie może nadać sobie roli moderatora ani zmienić wieku.
- [ ] Użytkownik spoza grupy nie może odczytywać, publikować ani usuwać jej wpisów.
- [ ] Zgłoszenie trafia do uprawnionej kolejki, a działania moderatora są audytowane.
- [ ] Zablokowany użytkownik nie może wznowić kontaktu przez alternatywną ścieżkę w aplikacji.
- [ ] Limity antyspamowe i logowanie zdarzeń działają bez ujawniania treści prywatnych w logach.
- [ ] Usunięcie konta, retencja, kopie zapasowe i obsługa incydentu zostały sprawdzone.
- [ ] Przeprowadzono niezależny przegląd bezpieczeństwa i testy penetracyjne odpowiednie do ryzyka.

## F. Moderacja i reagowanie

- Moderatorzy muszą być pełnoletni, przeszkoleni i działać według zatwierdzonych zasad.
- Nie obiecywać stałego monitoringu ani absolutnej poufności.
- Nie diagnozować, nie prowadzić terapii i nie zalecać zmian leczenia.
- W sytuacji bezpośredniego zagrożenia zdrowia lub życia w Polsce komunikat ma wskazywać numer alarmowy 112; moderatorzy stosują zatwierdzoną procedurę eskalacji.
- Nie wolno tworzyć automatycznych obietnic, że system wykryje wszystkie sytuacje kryzysowe.
- Ustalić dokumentowanie decyzji, kontrolę nadużyć moderatorów i możliwość odwołania.

## G. Bramki uruchomienia

1. **Odpowiedzialność:** dorosły administrator i moderatorzy formalnie wyznaczeni.
2. **Prawo i prywatność:** regulamin, polityka prywatności, analiza danych osób niepełnoletnich, retencja i ewentualna DPIA zatwierdzone.
3. **Implementacja:** osobny backend, uwierzytelnianie, izolacja grup, moderacja i audyt wdrożone.
4. **Odbiór:** wszystkie testy z sekcji E zaliczone; brak krytycznych i wysokich problemów bezpieczeństwa.
5. **Pilotaż:** zamknięty, ograniczony i nadzorowany przez dorosły zespół; dopiero po pisemnej zgodzie odpowiedzialnych osób.
6. **Publiczny start:** osobna decyzja administratora po analizie wyników pilotażu i potwierdzeniu gotowości operacyjnej.

## H. Stan obecny

Strona `grupa-wsparcia.html` pozostaje stroną informacyjną. Logowanie, rejestracja i dołączanie do grup pozostają wyłączone. W repozytorium nie należy umieszczać prawdziwych danych uczestników ani sekretów. Ten dokument nie zmienia konfiguracji produkcyjnej.
