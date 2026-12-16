# Poznaj się, zaprzyjaźnij się — plan przygotowania i bezpiecznego uruchomienia

## 1. Ustalenie produktu

„Poznaj się, zaprzyjaźnij się” jest modułem wewnątrz LOVE Story, a nie osobnym serwisem.

- Jedna marka, główna strona, nawigacja i spójny wygląd LOVE Story.
- Użytkownik wchodzi do modułu z poziomu LOVE Story.
- Nie tworzymy drugiej, niezależnej strony ani osobnego procesu rejestracji.
- Moduł może mieć własne role, uprawnienia, moderację i logicznie odseparowane dane. Wspólny wygląd nie oznacza nieograniczonego dostępu do danych.
- Nie zakładamy automatycznie, że istniejące logowanie lub baza LOVE Story są bezpieczne do przechowywania danych społecznościowych. Integracja wymaga przeglądu technicznego i bezpieczeństwa.

## 2. Zakres funkcjonalny — docelowy

1. Wejście do modułu z nawigacji LOVE Story.
2. Profil z minimalnym zestawem informacji i ustawieniami widoczności.
3. Lista zainteresowań i opis użytkownika, bez ujawniania danych kontaktowych.
4. Serduszko jako sygnał zainteresowania.
5. Dopasowanie po obustronnym zainteresowaniu.
6. Rozmowy dopiero po dopasowaniu i po wdrożeniu kontroli bezpieczeństwa.
7. Blokowanie, zgłaszanie, wyciszanie i kończenie kontaktu.
8. Moderacja zgłoszeń i treści, historia działań moderatorów.
9. Panel moderatora z indywidualnymi kontami, rolami i MFA.
10. Ustawienia prywatności, usuwania konta i danych.

## 3. Bezpieczny zakres pierwszego wydania

Pierwszy etap powinien być ograniczony do makiet i testów wewnętrznych. Po formalnym odbiorze można rozważyć pilotaż ograniczony do tekstowych profili i moderowanego katalogu. Nie włączać publicznych wiadomości ani zdjęć na starcie.

Warunki, zanim jakikolwiek użytkownik będzie mógł założyć profil:
- przegląd prawny i prywatności przez odpowiedzialną osobę dorosłą;
- jasne określenie grup wiekowych i skuteczna separacja przestrzeni;
- brak kontaktów między dorosłymi i osobami niepełnoletnimi;
- procedura zgłoszeń, blokowania i szybkiej reakcji moderatora;
- sprawdzone uprawnienia i izolacja rekordów w bazie;
- testy bezpieczeństwa, w tym testy dostępu między kontami;
- zatwierdzone regulaminy, polityka prywatności, retencja i procedura usuwania danych;
- wskazana osoba odpowiedzialna za ochronę uczestników i eskalację incydentów.

Wiadomości prywatne nie powinny być uruchamiane wyłącznie dlatego, że wystąpiło wzajemne serduszko. Potrzebne są dodatkowe zabezpieczenia, możliwość blokady i zgłoszenia, moderacja oraz procedury reagowania. Jeśli nie da się tego zapewnić, wiadomości pozostają wyłączone.

## 4. Ochrona osób niepełnoletnich

- Nie publikować dokładnej lokalizacji, szkoły, adresu, numeru telefonu ani bieżącego miejsca pobytu.
- Nie udostępniać danych kontaktowych w profilach.
- Nie dopuszczać do kontaktów dorosły–osoba niepełnoletnia.
- Zastosować odpowiednie dla wieku, odrębne przestrzenie i reguły dostępu.
- Nie uruchamiać publicznego wyszukiwania profili bez zatwierdzonej polityki widoczności.
- Zdjęcia pozostawić wyłączone do czasu wdrożenia moderacji, kontroli zgód i procesu usuwania.
- Zapewnić łatwe zgłaszanie, blokowanie i bezpieczne zakończenie kontaktu.

## 5. Architektura i bezpieczeństwo

- Przed integracją wykonać audyt obecnego uwierzytelniania, ról, tabel i polityk RLS.
- Nie wykorzystywać istniejących tabel produkcyjnych bez przeglądu.
- Rozdzielić uprawnienia modułu od uprawnień zwykłego użytkownika LOVE Story.
- Wymusić RLS dla wszystkich tabel dostępnych przez API; testować scenariusze użytkownika A próbującego odczytać lub zmienić dane użytkownika B.
- Operacje administracyjne wykonywać wyłącznie po stronie serwera; nigdy nie umieszczać kluczy service-role w przeglądarce.
- Konta moderatorów indywidualne, MFA, minimalne uprawnienia, rejestrowanie działań.
- Ograniczyć zbierane dane, okres przechowywania i dostęp do zgłoszeń.
- Nie wykorzystywać prywatnych wiadomości do reklam ani trenowania modeli.

## 6. Panel moderatora

Panel powinien zapewniać:
- kolejkę zgłoszeń i statusy spraw;
- kontekst ograniczony do niezbędnego minimum;
- blokowanie i ograniczanie kont zgodnie z procedurą;
- rejestr decyzji i uzasadnień;
- role moderatora i administratora;
- MFA i audyt dostępu;
- procedurę eskalacji sytuacji wymagających pomocy dorosłego opiekuna lub właściwych służb.

Panel nie może ujawniać moderatorom haseł ani niepotrzebnych danych użytkowników.

## 7. Dokumenty wymagane przed pilotażem

- regulamin modułu;
- polityka prywatności i informacja o przetwarzaniu danych;
- standard społeczności;
- zasady publikacji treści i zdjęć;
- procedura zgłoszeń, blokowania i eskalacji;
- zasady retencji i usuwania danych;
- plan reagowania na incydenty;
- checklista odbioru technicznego i testów bezpieczeństwa.

Dokumenty wymagają przeglądu i akceptacji przez odpowiedzialną osobę dorosłą oraz właściwego specjalistę. Ten plik jest planem roboczym, nie zatwierdzonym regulaminem ani opinią prawną.

## 8. Etapy prac i kryteria odbioru

### Etap A — projekt
- dopasować stronę informacyjną do decyzji, że moduł należy do LOVE Story;
- przygotować makiety profilu, serduszek, dopasowań, zgłoszeń i panelu moderatora;
- zatwierdzić zakres danych i zasady widoczności.

### Etap B — przegląd i projekt techniczny
- przeprowadzić audyt istniejącego logowania i bazy;
- zaprojektować role, uprawnienia i polityki dostępu;
- przygotować środowisko testowe dopiero po sprawdzeniu kosztów i uzyskaniu zgody uprawnionego dorosłego administratora.

### Etap C — implementacja testowa
- wdrożyć wyłącznie w środowisku testowym;
- uruchomić testy RLS, autoryzacji, blokowania, zgłoszeń i usuwania danych;
- wykonać przegląd bezpieczeństwa i testy akceptacyjne.

### Etap D — decyzja o pilotażu
- wymagana pisemna akceptacja odpowiedzialnego dorosłego administratora;
- potwierdzenie procedur moderacji i ochrony uczestników;
- brak krytycznych błędów bezpieczeństwa;
- dopiero wtedy decyzja o ograniczonym pilotażu.

### Etap E — rozszerzanie
Zdjęcia, wiadomości i szersza dostępność mogą być rozważane osobno po ocenie ryzyka. Żaden etap nie uruchamia się automatycznie.

## 9. Aktualny status

- Strona informacyjna jest opublikowana w LOVE Story.
- Formularze logowania i rejestracji są wyłączone.
- Nie ma potwierdzonego działającego modułu profili, serduszek, dopasowań ani wiadomości.
- Panel moderatora i backend nie są uruchomione jako funkcjonalne narzędzia.
- Ten dokument opisuje plan; nie oznacza wdrożenia backendu ani zatwierdzenia pilotażu.
