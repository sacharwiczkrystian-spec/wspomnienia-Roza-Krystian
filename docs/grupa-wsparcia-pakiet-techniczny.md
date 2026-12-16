# Grupa Wsparcia LOVE Story — techniczny pakiet przygotowawczy

**Status: przygotowane do przeglądu; niczego nie wdrożono do bazy ani nie włączono publicznie.**

## Co zawiera pakiet
- `docs/grupa-wsparcia-schemat-wstepny.sql` — szkic prywatnego modelu danych z domyślnym brakiem dostępu z klienta.
- `docs/grupa-wsparcia-izolacja-istniejacy-projekt.sql` — dodatkowy, niewykonany szkic jawnego odebrania uprawnień rolom klienckim i ustawienia domyślnych uprawnień w schemacie `support_private` w istniejącym projekcie.
- `docs/grupa-wsparcia-pakiet-wdrozeniowy.md` — wcześniejsza lista decyzji i warunków odbioru.
- `docs/grupa-wsparcia-plan-uruchomienia.md` — zakres pierwszego wydania i zasady separacji grup.
- `panel-moderacji-grupa-wsparcia.html` — statyczny ekran koncepcyjny, niepodłączony do danych ani logowania.

## Zakres MVP do dalszej implementacji
1. Oddzielny projekt Supabase w regionie UE, niezależny od głównej aplikacji.
2. Konta tworzone wyłącznie na podstawie zaproszenia i zatwierdzane przez dorosłego administratora.
3. Trzy odseparowane przedziały: 13–15, 16–17 i 18+. Bez kontaktu między osobami niepełnoletnimi i dorosłymi.
4. Zamknięte grupy tekstowe; wpisy wstrzymane do moderacji w pilotażu.
5. Zgłaszanie treści, blokowanie kontaktu, kolejka zgłoszeń i rejestr działań moderatorów.
6. Brak wiadomości prywatnych, profili publicznych, wyszukiwarki uczestników, zdjęć, lokalizacji i załączników w pierwszej wersji.
7. Jasny komunikat, że grupa nie jest usługą ratunkową, diagnozą ani leczeniem.

## Wariant wykorzystania istniejącego projektu — ograniczenia
- Osobny schemat `support_private` może ograniczyć przypadkowy dostęp przez Data API, jeśli nie jest wystawiony i nie ma uprawnień dla ról klienckich.
- To nie daje takiej izolacji jak osobny projekt: nadal wspólne są uprawnienia właścicieli, infrastruktura, kopie zapasowe, logi, limity, awarie i część konfiguracji.
- Nie wolno zmieniać globalnych ustawień, tabel, funkcji ani uprawnień głównej aplikacji w ramach tego przygotowania.
- `docs/grupa-wsparcia-izolacja-istniejacy-projekt.sql` to wyłącznie szkic do przeglądu i testowego uruchomienia po zatwierdzeniu. Nie był wykonywany.

## Ważne właściwości szkicu SQL
- Tabele znajdują się w schemacie `support_private`, który nie powinien być wystawiony w Data API.
- RLS jest włączone na każdej tabeli.
- Szkic nie nadaje uprawnień `anon` ani `authenticated` i nie tworzy polityk dostępu. To celowe ustawienie fail-closed.
- Bez poprawnych polityk klient nie ma dostępu; to nie jest gotowa aplikacja.
- Nie ma funkcji `SECURITY DEFINER`, triggerów, publicznych RPC ani sekretów.
- Przed użyciem trzeba zweryfikować uprawnienia schematu, retencję i kompletność polityk.

## Kolejność wdrożenia po zatwierdzeniu
1. Dorosły właściciel projektu potwierdza odpowiedzialność, budżet i podmiot przetwarzający dane.
2. Specjalista prawny i osoba ds. ochrony danych oceniają podstawę przetwarzania, wymagane zgody, retencję, obowiązki informacyjne i potrzebę DPIA.
3. Specjalista ds. bezpieczeństwa przegląda architekturę, model uprawnień i testy separacji wiekowej.
4. Tworzy się osobny projekt Supabase w UE dopiero po sprawdzeniu ceny i uzyskaniu zgody płatnika.
5. Migracje wdraża się najpierw do środowiska testowego. Nie używa się istniejącego głównego projektu.
6. Implementuje się serwerowe endpointy z kontrolą roli po stronie serwera; nie ufa się `user_metadata` jako źródłu uprawnień.
7. Dodaje się i testuje polityki RLS dla każdego typu operacji, w tym próby dostępu do cudzych rekordów i między grupami wiekowymi.
8. Wdraża się moderatorów, procedury dyżurów, eskalacji i zastępstw; panel moderatora wymaga MFA i rejestruje działania.
9. Przeprowadza się testy bezpieczeństwa, prywatności, kopii zapasowych, usuwania danych i obsługi incydentów.
10. Dorosły administrator oraz właściwi specjaliści podpisują protokół odbioru. Dopiero wtedy można rozważyć mały, zaproszeniowy pilotaż.

## Warunki blokujące uruchomienie
- brak dorosłego administratora i formalnie wyznaczonych moderatorów;
- brak zatwierdzonych zasad ochrony małoletnich i ścieżki eskalacji;
- brak oceny prawnej i prywatności;
- nieprzetestowane RLS, role lub separacja grup wiekowych;
- dostęp do danych przez `anon`, nieuprawnionego użytkownika lub moderatora spoza zakresu;
- brak MFA dla panelu administracyjnego;
- brak procedury zgłoszeń, blokowania, usuwania danych i reagowania na incydenty;
- niejasna retencja lub zbieranie danych, których usługa nie potrzebuje.

## Stan elementów
| Element | Stan |
|---|---|
| Koncepcyjny ekran moderatora | statyczny, bez backendu |
| Dokumentacja wdrożeniowa | przygotowana do zatwierdzenia |
| Szkic schematu SQL | przygotowany, nieuruchomiony |
| Logowanie i zatwierdzanie uczestników | niezaimplementowane dla tej usługi |
| RLS i testy dostępu | niezaimplementowane i nieprzetestowane |
| Kolejka zgłoszeń i akcje moderatorów | niepodłączone |
| Publiczna rejestracja i dołączanie | wyłączone |

**Decyzja bezpieczeństwa:** nie włączać rejestracji, logowania uczestników ani dołączania do grup na podstawie samego istnienia tych plików. To dokumentacja i bezpieczny punkt startowy, nie certyfikat gotowości.