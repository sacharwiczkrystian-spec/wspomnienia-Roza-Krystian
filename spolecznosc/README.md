# LOVE Story Społeczność — bezpieczny szkielet

## Stan
To jest statyczna strona informacyjna pod adresem `/spolecznosc/`. Nie ma rejestracji, logowania, profili, uploadu zdjęć, serduszek, dopasowań, wiadomości ani przechowywania danych użytkowników.

## Założenia produktu
- Dwie niezależne przestrzenie: 13–17 oraz 18+.
- Dla osób 13–17 lat: społeczność rówieśnicza o charakterze koleżeńskim i wsparciowym, bez funkcji randkowych i bez prywatnych rozmów 1:1 na etapie uruchomienia.
- Dorośli nie mogą wyszukiwać, przeglądać ani kontaktować się z osobami niepełnoletnimi.
- Wybór kafelka na stronie nie weryfikuje wieku.
- Dane profilu mają być minimalne; brak publicznych danych kontaktowych i dokładnej lokalizacji.
- Zdjęcia pozostają wyłączone do czasu wdrożenia moderacji, kontroli dostępu i usuwania metadanych EXIF.

## Wymagania przed backendem
1. Zaprojektować proces weryfikacji kategorii wieku, proporcjonalny do ryzyka i minimalizujący gromadzenie danych.
2. Ustalić osobne role, tabele lub jednoznaczne partycjonowanie danych według kategorii wieku.
3. Wymusić izolację kategorii wieku po stronie serwera i RLS; nie polegać na filtrach frontendowych.
4. Dodać testy negatywne: użytkownik jednej kategorii nie może odczytać ani wyszukać danych drugiej kategorii, także przez bezpośrednie API.
5. Zaprojektować procedury zgłaszania, blokowania, moderacji i eskalacji.
6. Przygotować regulamin, politykę prywatności, zasady retencji i usuwania danych oraz procedury dla osób niepełnoletnich.
7. Przeprowadzić przegląd bezpieczeństwa i testy przed włączeniem jakichkolwiek funkcji interaktywnych.

## Zasady techniczne
- Nigdy nie umieszczać kluczy serwisowych, tokenów administracyjnych ani sekretów w HTML/JS po stronie klienta.
- Włączyć MFA dla kont administratorów i moderatorów.
- Ograniczyć uprawnienia do minimum; rejestrować działania administracyjne bez zapisywania haseł i tokenów.
- Upload zdjęć: prywatny bucket, limity rozmiaru/formatu, skanowanie, moderacja przed publikacją, usuwanie EXIF, podpisane krótkotrwałe URL-e.
- Wiadomości (jeśli kiedykolwiek wdrożone): kontrola dostępu po stronie serwera, limity antyspamowe, blokady, zgłoszenia, retencja i możliwość zakończenia kontaktu.
- Nie wdrażać funkcji lokalizacji, śledzenia, publicznego wyszukiwania po danych osobowych ani kontaktów między kategoriami wieku.

## Pliki
- `index.html` — publiczny, statyczny portal projektu.
- `chats.html` — interaktywna makieta czatów grupowych oraz koncepcyjnego widoku rozmowy 1:1 wyłącznie dla dorosłych; nie wysyła ani nie zapisuje wiadomości.

## Makiety komunikacji
- Wiek 13–17: wyłącznie moderowane pokoje grupowe, bez prywatnych rozmów 1:1 i bez funkcji randkowych.
- Wiek 18+: podgląd grup i koncepcyjnego prywatnego czatu dostępnego dopiero po wzajemnej zgodzie.
- Obecny interfejs jest demonstracją bez backendu; nie wolno traktować go jako działającego komunikatora.
