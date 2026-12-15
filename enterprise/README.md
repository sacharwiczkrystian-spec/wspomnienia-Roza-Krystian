# LOVE Story Enterprise

Ten katalog opisuje przygotowanie prawdziwego zarządzania urządzeniami Android przez Android Management API (AMA).

## Ważne: stan wdrożenia

To jest bezpieczny szkielet projektu i dokumentacja wdrożeniowa, a nie aktywna usługa EMM. Nie utworzono organizacji Android Enterprise, nie uzyskano dostępu produkcyjnego do Android Management API i nie wydano działających tokenów rejestracyjnych. Nie wolno przedstawiać kodów demonstracyjnych jako prawdziwych kodów Android Enterprise.

## Docelowa architektura

- Panel administratora: uwierzytelniony interfejs do zarządzania flotą.
- Backend: tworzy i unieważnia sesje rejestracji, przechowuje identyfikatory urządzeń i audytuje działania administratorów.
- Android Management API: Google zarządza politykami i rejestracją urządzeń.
- Aplikacja LOVE Story: osobna aplikacja Android, wdrażana jako aplikacja zarządzana; funkcja pływającego logo wymaga osobnego uprawnienia Android i zgody użytkownika, jeśli nie jest dozwolona przez politykę.
- Baza danych: przechowuje wyłącznie niezbędne dane organizacji, urządzeń i statusów; sekrety API przechowywane wyłącznie po stronie serwera.

## Warunki przed uruchomieniem

1. Uprawniony dorosły administrator organizacji musi potwierdzić, że ma prawo zarządzać wskazanymi urządzeniami i uzyskać zgody ich właścicieli.
2. Zarejestrować organizację i uzyskać dostęp do Android Management API zgodnie z aktualnymi wymaganiami Google.
3. Skonfigurować projekt Google Cloud, włączyć Android Management API i skonfigurować konto usługi zgodnie z dokumentacją Google.
4. Wdrożyć backend HTTPS. Klucze prywatne i tokeny nigdy nie trafiają do przeglądarki, APK, repozytorium ani kodu źródłowego.
5. Zaimplementować backendowe tworzenie enrollment tokens przez Android Management API. Tokeny powinny mieć krótki czas życia, zakres jednego przypisania i możliwość unieważnienia.
6. Zaimplementować webhooki/odczyt stanu urządzeń, audyt, ograniczenia dostępu administratorów i procedurę usuwania danych.
7. Przetestować na urządzeniu testowym, którego właściciel wyraził zgodę. Fully managed provisioning może wymagać wyczyszczenia urządzenia i obejmuje szerokie zarządzanie nim.

## Zasady bezpieczeństwa

- Nie generować lokalnie ciągów znaków i nie nazywać ich kodami Android Enterprise.
- Nie przechowywać sekretów w GitHub ani w zmiennych frontendu.
- Nie wdrażać polityk blokujących użytkownikowi dostęp do urządzenia, ukrywających monitoring ani zbierających treść prywatnych aplikacji.
- Przed rejestracją wyświetlić użytkownikowi czytelne informacje o zakresie zarządzania i skutkach, w tym możliwym przywróceniu ustawień fabrycznych.
- Zapewnić możliwość wyrejestrowania i usunięcia urządzenia zgodnie z polityką organizacji.

## Oficjalne źródła

- https://developers.google.com/android/management/introduction
- https://developers.google.com/android/management/provision-device
- https://developers.google.com/android/management/reference/rest/v1/enterprises.enrollmentTokens
- https://developers.google.com/android/management/policies

## Kolejne etapy implementacji

- [ ] Potwierdzenie uprawnień i zgód organizacji przez administratora.
- [ ] Rejestracja i autoryzacja organizacji Android Enterprise.
- [ ] Backend HTTPS i bezpieczne przechowywanie sekretów.
- [ ] Endpointy panelu administratora do tworzenia i unieważniania tokenów.
- [ ] Lista urządzeń, statusów, polityk i dziennik audytowy.
- [ ] Zarządzana publikacja aplikacji LOVE Story.
- [ ] Test rejestracji na urządzeniu testowym.
