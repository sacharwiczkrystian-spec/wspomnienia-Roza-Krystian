# Poznaj się — pakiet przygotowawczy LOVE Story

## Status

Ten dokument jest pakietem przygotowawczym. Nie oznacza uruchomienia prawdziwej społeczności ani zgody na przetwarzanie danych uczestników.

- Serwis nadrzędny: LOVE Story.
- Moduł: Poznaj się.
- Budżet dodatkowy: 0 zł. Nie tworzyć płatnych projektów, usług, planów ani zasobów.
- Obecna strona demonstracyjna używa wyłącznie fikcyjnych danych i lokalnych interakcji.
- Rejestracja, profile prawdziwych osób, publikowanie, komentarze, dopasowania i prywatne wiadomości pozostają wyłączone.

## Zakres funkcjonalny docelowego modułu

1. Profil: pseudonim, krótki opis i zainteresowania; bez publicznego adresu, szkoły, telefonu ani dokładnej lokalizacji.
2. Grupy tematyczne: katalog tematów, opis zasad i widoczność treści kontrolowana przez uprawnienia.
3. Wpisy i komentarze: dopiero po wdrożeniu moderacji przed publikacją lub skutecznego mechanizmu szybkiego ukrywania i eskalacji.
4. Reakcje: proste reakcje bez ujawniania prywatnych danych.
5. Bezpieczeństwo: zgłoszenie, blokowanie, limity nadużyć i czytelne zasady.
6. Moderacja: indywidualne konta, role o minimalnych uprawnieniach, MFA, rejestr działań i procedura eskalacji.
7. Prywatność: minimalizacja danych, jasne okresy retencji, procedura usuwania danych i brak reklamowego profilowania.

## Warunki bezwzględne przed pilotem

- Dorosły administrator odpowiedzialny za usługę zatwierdza regulamin, politykę prywatności, procedury moderacji i plan reagowania.
- Niezależny przegląd bezpieczeństwa i prywatności obejmuje uwierzytelnianie, autoryzację, dostęp do danych, kopie zapasowe, logowanie i usuwanie danych.
- Dostęp uczestników jest odpowiednio rozdzielony według zatwierdzonych zasad ochrony wieku; nie może dochodzić do kontaktu dorosłych z nieletnimi w ramach funkcji społecznościowych.
- Brak publicznego ujawniania danych kontaktowych, szkoły, dokładnej lokalizacji i informacji o bieżącym położeniu.
- Moderacja ma obsadę, szkolenie, dyżury i zatwierdzone procedury reagowania na zgłoszenia.
- Funkcje publikowania, komentarzy i kontaktu są testowane na danych syntetycznych.
- Wszystkie krytyczne testy dostępu kończą się wynikiem pozytywnym.
- Koszt uruchomienia i utrzymania wynosi 0 zł; jeśli wymagany element nie mieści się w tym limicie, wdrożenie zostaje wstrzymane zamiast automatycznie aktywować płatny plan.

## Zasady architektury

- Nie podłączać modułu do istniejącej bazy LOVE Story bez osobnego audytu i zatwierdzenia.
- Nie przechowywać danych wrażliwych w publicznie dostępnych tabelach bez odpowiednich ograniczeń.
- Każde żądanie serwerowe sprawdza tożsamość i uprawnienia po stronie serwera.
- Nie używać sekretów administracyjnych w kodzie przeglądarki.
- Dostęp moderatora jest ograniczony do niezbędnego zakresu i rejestrowany.
- Środowisko testowe używa wyłącznie danych fikcyjnych.
- Nie aktywować wiadomości prywatnych w pierwszym pilotażu.

## Minimalny plan testów odbiorowych

- Użytkownik nie może odczytać ani zmienić cudzego profilu poza zakresem publicznie zatwierdzonym.
- Użytkownik nie może uzyskać dostępu do grupy, do której nie ma uprawnień.
- Zablokowany użytkownik nie może kontynuować niepożądanego kontaktu.
- Zgłoszenie trafia do kolejki moderatora i ma identyfikator oraz status.
- Moderator może wykonać wyłącznie dozwolone działania; każda czynność jest audytowana.
- Konto bez wymaganej dodatkowej ochrony nie uzyskuje dostępu do panelu moderacji.
- Usunięcie konta i retencja danych działają zgodnie z zatwierdzoną polityką.
- Próby dostępu bez uprawnień kończą się odmową po stronie serwera, nie tylko ukryciem elementu interfejsu.

## Kryteria decyzji o uruchomieniu

Uruchomienie pilotażu można rozważyć dopiero po spełnieniu wszystkich warunków bezwzględnych, pozytywnym przejściu testów oraz udokumentowanym zatwierdzeniu przez odpowiedzialnego dorosłego administratora i właściwych opiekunów bezpieczeństwa/prywatności.

Do tego czasu publiczna rejestracja, prawdziwe profile, publikowanie, komentarze, dopasowania i prywatne wiadomości pozostają wyłączone.

## Rejestr stanu

- [x] Ustalono, że moduł należy do LOVE Story, a nie do osobnego serwisu.
- [x] Ustalono limit dodatkowych kosztów: 0 zł.
- [x] Przygotowano zakres funkcjonalny i kryteria bezpieczeństwa.
- [ ] Audyt istniejącej infrastruktury i decyzja o izolowanym zapleczu.
- [ ] Zatwierdzenie dokumentów przez odpowiedzialnego dorosłego administratora.
- [ ] Implementacja backendu i testy bezpieczeństwa.
- [ ] Formalna decyzja o pilotażu.

**Ważne:** samo opublikowanie tej dokumentacji ani demonstracyjnego interfejsu nie uruchamia usługi i nie stanowi zgody na przetwarzanie danych prawdziwych uczestników.
