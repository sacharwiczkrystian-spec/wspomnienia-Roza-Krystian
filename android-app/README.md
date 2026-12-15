# LOVE Story – Tryb Korporacyjny (Android)

Starter aplikacji natywnej dla telefonów Android, w tym Redmi A5.

## Stan
To jest szkielet projektu, nie gotowa aplikacja do instalacji. Strona LOVE Story jest statyczną stroną WWW i sama nie może wyświetlać logo nad innymi aplikacjami. Do tego potrzebna jest osobna aplikacja Android.

## Plan funkcji
- aktywacja kodem weryfikowanym przez HTTPS na serwerze (bez kodu wpisanego na stałe w APK);
- ekran z instrukcją nadania uprawnienia „Wyświetlanie nad innymi aplikacjami”;
- pływające, przesuwalne logo i małe menu;
- wyłączenie usługi i cofnięcie uprawnienia;
- bez śledzenia ekranu, treści innych aplikacji ani przechwytywania wpisywanych danych.

## Ważne przed uruchomieniem
1. Otwórz folder `android-app` w Android Studio.
2. Skonfiguruj Android SDK i Gradle.
3. Zaimplementuj endpoint aktywacji po stronie serwera. Aplikacja ma odmawiać aktywacji, dopóki serwer nie potwierdzi kodu.
4. Ustaw własny, zatwierdzony identyfikator pakietu i podpisz aplikację.
5. Przetestuj zgodę na nakładkę, powiadomienia, zatrzymywanie usługi i oszczędzanie baterii na Redmi A5.

Nie publikuj kodu aktywacyjnego w aplikacji ani w repozytorium. Samo ukrycie kodu w APK nie zabezpiecza go.
