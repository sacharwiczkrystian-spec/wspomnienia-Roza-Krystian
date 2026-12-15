# LOVE Story — pływające logo Android

Prosta aplikacja Android dla własnego telefonu. Pokazuje niewielką, przesuwaną etykietę „♡ LOVE” nad innymi aplikacjami.

## Funkcje
- użytkownik sam nadaje uprawnienie „Wyświetlanie nad innymi aplikacjami” w ustawieniach Androida;
- przycisk „Pokaż logo” uruchamia nakładkę;
- logo można przesuwać palcem;
- przycisk „Ukryj logo / wyłącz” zatrzymuje usługę i usuwa logo;
- stałe powiadomienie Androida informuje, że nakładka jest aktywna;
- brak śledzenia ekranu, odczytu tekstu, klawiatury, zrzutów ekranu lub interakcji z innymi aplikacjami.

## Budowanie
1. Otwórz folder `android-app` w Android Studio.
2. Zainstaluj Android SDK 35 i JDK zgodne z Android Gradle Plugin 8.9.2.
3. Uruchom Gradle Sync, a następnie Build > Build APK(s).
4. Zainstaluj APK na własnym Redmi A5. Przed włączeniem nakładki zapoznaj się z komunikatem systemowym i nadaj uprawnienie tylko jeśli chcesz.

To jest kod źródłowy do zbudowania. Nie jest to jeszcze podpisany ani przetestowany APK. Android może wymagać dodatkowego dostosowania konfiguracji usługi foreground do wersji systemu i zasad sklepu. Nie używaj na cudzych urządzeniach bez ich świadomej zgody.
