# LOVE Story Chat — plan testów RLS i odbioru

**Tylko plan testów. Nie uruchamiać na produkcji.** Testy wymagają odizolowanego projektu i fikcyjnych kont.

## Przygotowanie

Utworzyć sześć fikcyjnych kont:
- A i B: obie grupy wiekowe 13–15, zatwierdzone w testowej tabeli eligibility.
- C: grupa 16–17, zatwierdzona.
- D: grupa 13–15, ale bez zatwierdzenia.
- E: grupa 13–15, zatwierdzona, ale brak zaakceptowanej relacji z A.
- F: konto bez relacji z A i B.

Nie używać prawdziwych danych nastolatków ani prawdziwych zgód opiekunów w testach.

## Oczekiwane wyniki

| Test | Działanie | Oczekiwany wynik |
|---|---|---|
| 1 | A rozpoczyna rozmowę z B, gdy obie strony mają zaakceptowaną relację i zatwierdzenie | Dozwolone |
| 2 | B otwiera tę samą rozmowę | Widzi tę samą rozmowę, bez duplikatu |
| 3 | F próbuje odczytać rozmowę A–B | Odmowa RLS / brak wierszy |
| 4 | A próbuje wysłać wiadomość z sender_id ustawionym na B | Odmowa |
| 5 | A próbuje pisać do E bez zaakceptowanej relacji | Odmowa |
| 6 | A próbuje pisać do C z innej grupy wiekowej | Odmowa |
| 7 | A próbuje pisać do D bez zatwierdzonego dostępu | Odmowa |
| 8 | B blokuje A | Nowe wiadomości A↔B i rozpoczęcie rozmowy są blokowane |
| 9 | A blokuje B | Nowe wiadomości A↔B i rozpoczęcie rozmowy są blokowane |
| 10 | Po blokadzie A lub B dowolna ze stron próbuje odczytać historię | Odmowa; blokada odcina również dostęp do historii |
| 11 | A usuwa własną blokadę, ale B nadal blokuje A | Nadal odmowa wysyłania |
| 12 | A usuwa własną blokadę, a B nie blokuje A | Wysyłanie znów możliwe, jeśli inne warunki nadal są spełnione |
| 13 | anon próbuje czytać lub pisać | Odmowa |
| 14 | A zgłasza B w rozmowie A–B | Zgłoszenie przyjęte; A nie może odczytać tabeli zgłoszeń |
| 15 | A próbuje zgłosić osobę spoza rozmowy | Odmowa |
| 16 | A próbuje wysłać pustą wiadomość lub ponad 2000 znaków | Odmowa |

## Dodatkowe kontrole

1. Zweryfikować, że `love_story_private` nie jest wystawiony przez Data API.
2. Zweryfikować, że tabela `chat_access_eligibility` nie ma polityk dostępu dla `anon` ani `authenticated`.
3. Zweryfikować, że klient nie ma uprawnień UPDATE/DELETE do wiadomości ani SELECT do zgłoszeń.
4. Sprawdzić, czy funkcje SECURITY DEFINER mają stały `search_path`, minimalne EXECUTE grants i właściciela zaufanego administratora.
5. Sprawdzić publikację `supabase_realtime` oraz odbiór zdarzeń przez uczestników; testować też konto F.
6. Uruchomić Supabase Security Advisor i przejrzeć wszystkie nowe ostrzeżenia.
7. Zweryfikować proces weryfikacji wieku i zgody opiekuna poza aplikacją. Flaga `guardian_consent_confirmed` sama w sobie nie jest dowodem zgody.
8. Wykonać testy prywatności, retencji, usuwania konta, obsługi zgłoszeń i reakcji moderatora.

## Warunki odbioru

- Wszystkie testy negatywne muszą zakończyć się odmową po stronie serwera.
- Brak wycieku wiadomości, list blokad, zgłoszeń i danych kwalifikacji do konta F lub anon.
- Brak kontaktów między różnymi grupami wiekowymi.
- Brak możliwości samodzielnego nadania sobie statusu zatwierdzonego.
- Procedura zgłoszeń i moderacji musi być gotowa przed pilotem.

Nie przechodzić do produkcji, jeśli choć jeden test negatywny nie przejdzie.

## Dodatkowe testy procesu administratora i grup wiekowych

| Test | Działanie | Oczekiwany wynik |
|---|---|---|
| 17 | Zwykły użytkownik wywołuje `admin_list_chat_access_requests` | Odmowa |
| 18 | Zwykły użytkownik wywołuje `admin_review_chat_access` | Odmowa |
| 19 | Użytkownik próbuje zmienić status własnego wniosku przez UPDATE | Odmowa |
| 20 | Użytkownik próbuje samodzielnie wstawić rekord eligibility | Odmowa |
| 21 | Administrator zatwierdza wniosek bez grupy wiekowej | Odmowa |
| 22 | Administrator zatwierdza wniosek bez referencji weryfikacji | Odmowa |
| 23 | Administrator zatwierdza po weryfikacji i wybiera 13–15 | Dostęp zatwierdzony, grupa przypisana przez administratora |
| 24 | Administrator zmienia grupę z 13–15 na 16–17 | Zmiana audytowana; rozmowy z poprzedniej grupy niedostępne |
| 25 | Administrator cofa dostęp | eligibility.approved=false; dalszy dostęp do czatu zablokowany |
| 26 | Osoba spoza admin_users próbuje użyć panelu | RPC odmawia; brak danych wniosków |
| 27 | Administrator odrzuca wniosek | Status rejected, brak dostępu |
| 28 | Konto z cofniętym dostępem próbuje ponownie wysłać wiadomość | Odmowa RLS |
| 29 | Użytkownik próbuje wstawić wniosek innej osoby | Odmowa |
| 30 | Zwykły użytkownik próbuje czytać dziennik audytowy | Odmowa |
 
Dodatkowo sprawdzić, że `admin_users` jest zarządzane wyłącznie przez zaufany proces właściciela projektu i że nie ma możliwości nadania sobie tej roli przez API klienta.


## Testy zaproszeń do znajomych — akceptacja przed czatem

| Test | Działanie | Oczekiwany wynik |
|---|---|---|
| 31 | Odbiorca widzi własne zaproszenia ze statusem pending | Dozwolone wyłącznie dla odbiorcy |
| 32 | Odbiorca akceptuje własne zaproszenie pending | Status zmienia się na accepted |
| 33 | Odbiorca odrzuca własne zaproszenie pending | Status zmienia się na declined |
| 34 | Nadawca próbuje zaakceptować zaproszenie wysłane do innej osoby | Odmowa RLS |
| 35 | Użytkownik próbuje zmienić status zaproszenia, które nie jest pending | Brak zmiany / odmowa |
| 36 | Użytkownik próbuje otworzyć lub utworzyć czat przed akceptacją | Odmowa przez polityki RLS |
| 37 | Po zaakceptowaniu zaproszenia obie osoby spełniają warunki dostępu i grupy wiekowej | Rozmowa może zostać utworzona i używana |
| 38 | Zaproszenie zostaje odrzucone | Rozmowa pozostaje niedostępna |
| 39 | Użytkownik spoza relacji próbuje odczytać zaproszenie | Brak wierszy / odmowa RLS |

Ważne: istniejąca polityka friend_requests_receiver_update dopuszcza odbiorcy przejście wyłącznie z pending do accepted lub declined. Nie dodawać klientowi prawa do samodzielnej zmiany statusu na accepted poza tym warunkiem.


### Dodatkowe testy uprawnień do akceptacji zaproszeń

| Test | Działanie | Oczekiwany wynik |
|---|---|---|
| 40 | Odbiorca próbuje zmienić from_user, to_user, id lub daty zaproszenia | Odmowa z powodu braku uprawnienia kolumnowego |
| 41 | anon próbuje odczytać, dodać lub zmienić zaproszenie | Odmowa |
| 42 | Odbiorca zmienia wyłącznie status pending na accepted | Dozwolone |
| 43 | Odbiorca zmienia wyłącznie status pending na declined | Dozwolone |
| 44 | Odbiorca próbuje ponownie zmienić status po zakończeniu zaproszenia | Brak zmiany / odmowa |

Przed wdrożeniem sprawdzić, czy żaden inny ekran portalu nie polega na aktualizacji innych kolumn tabeli friend_requests.

## Testy dodane dla prywatności zgłoszeń i moderacji

| Test | Działanie | Oczekiwany wynik |
|---|---|---|
| 45 | Zwykły użytkownik próbuje odczytać `chat_reports` bezpośrednio | Odmowa; brak SELECT grant i brak polityki SELECT |
| 46 | Zwykły użytkownik próbuje zmienić status lub notatkę zgłoszenia | Odmowa; brak UPDATE grant |
| 47 | Zwykły użytkownik wywołuje `admin_list_chat_reports` | Odmowa |
| 48 | Zwykły użytkownik wywołuje `admin_review_chat_report` | Odmowa |
| 49 | Administrator pobiera kolejkę zgłoszeń | Dozwolone wyłącznie przez RPC po sprawdzeniu `admin_users` |
| 50 | Administrator oznacza zgłoszenie jako reviewing/resolved/dismissed | Status i dane moderatora zapisane przez RPC |
| 51 | Użytkownik próbuje bezpośrednio wstawić wniosek do `chat_access_requests` | Odmowa; wnioski tylko przez `chat_access_request()` |
| 52 | Użytkownik blokuje drugą stronę, a potem próbuje odczytać historię | Odmowa po stronie serwera |
| 53 | Użytkownik próbuje zgłosić wiadomość, której nadawca nie jest wskazanym zgłaszanym użytkownikiem | Odmowa |
| 54 | Administrator wywołuje RPC moderacji z nieobsługiwanym lub pustym statusem | Odmowa |
