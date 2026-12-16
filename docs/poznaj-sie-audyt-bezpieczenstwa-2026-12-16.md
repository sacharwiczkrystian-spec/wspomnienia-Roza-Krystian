# Audyt bezpieczeństwa — Poznaj się / LOVE Story

**Data:** 16 grudnia 2026  
**Typ:** przegląd read-only konfiguracji Supabase i kodu stron modułu  
**Wynik:** NEGATYWNY dla uruchomienia prawdziwej społeczności  
**Zmiany w systemie:** nie wprowadzano żadnych zmian

## Zakres i ograniczenia

Sprawdzono:
- aktualny raport Security Advisor dla aktywnego projektu Supabase LOVE Story `khggputlakhupiypybic`;
- kod strony `poznaj-sie.html`;
- stronę `grupa-wsparcia.html`;
- stronę `panel-moderacji-grupa-wsparcia.html`.

Nie przeprowadzano testów penetracyjnych, testów logowania na kontach, przeglądu wszystkich funkcji SQL, przeglądu sekretów środowiskowych, testów infrastruktury Vercel ani audytu prawnego. Wynik nie jest certyfikatem bezpieczeństwa.

## Wyniki automatycznego Security Advisor

Kontrola bezpieczeństwa zakończyła się statusem `complete` i wykazała:

### Ostrzeżenia

1. **10 funkcji SECURITY DEFINER dostępnych dla roli anon.** Advisor wskazuje m.in. `admin_list_training_users()`, `admin_set_training_code(...)`, `lookup_recruitment_status(...)`, `verify_staff_id_card(...)` i funkcje powiadomień. Są to funkcje w schemacie `public`, wywoływalne przez endpointy RPC. Ich dostępność może być zamierzona w części przypadków, ale każda wymaga przeglądu kodu, walidacji uprawnień i minimalizacji EXECUTE. Do czasu weryfikacji należy traktować to jako ryzyko wysokiego priorytetu.
2. **15 funkcji SECURITY DEFINER dostępnych dla authenticated.** Wśród nich są funkcje administracyjne dotyczące kart identyfikacyjnych, szkoleń, statystyk i funkcje powiadomień. Samo zalogowanie nie może oznaczać uprawnienia administratora. Należy sprawdzić każdą funkcję osobno i ograniczyć EXECUTE do właściwych ról.
3. **Ochrona przed hasłami ujawnionymi w wyciekach jest wyłączona.** Zalecane włączenie w ustawieniach Supabase Auth przed uruchomieniem jakichkolwiek nowych kont.

### Informacja

4. **5 tabel ma RLS włączone, ale nie ma polityk:** `public.kv_store_d14e403a`, `public.partner_company_subscriptions`, `public.phone_registration_rate_limits`, `public.service_collaboration_accounts`, `public.site_daily_visitors`. Brak polityk zwykle oznacza blokadę dostępu przez RLS, a nie automatyczny wyciek, ale trzeba potwierdzić zamierzony model dostępu i uprawnienia SQL.

## Przegląd kodu stron

- `poznaj-sie.html` zawiera fikcyjne profile i lokalne interakcje JavaScript. Komunikat na stronie informuje, że nie ma prawdziwych kont, trwałego zapisu, dopasowań ani wiadomości.
- `grupa-wsparcia.html` pokazuje nieaktywne, wyłączone kontrolki logowania i rejestracji.
- `panel-moderacji-grupa-wsparcia.html` jest statycznym szkieletem bez logowania, kolejki ani działań na prawdziwych danych.
- W badanych plikach nie znaleziono implementacji backendu społeczności, autoryzacji uczestników ani trwałego przetwarzania danych grupy. To ogranicza aktualne ryzyko ujawnienia danych przez te konkretne demonstracyjne strony, ale oznacza też, że nie są one działającą społecznością.

## Decyzja

**Nie dopuszczać obecnej infrastruktury do uruchomienia prawdziwych profili, grup, postów, komentarzy, dopasowań ani wiadomości.**

Nie należy podłączać modułu do istniejącego projektu Supabase bez osobnego przeglądu i usunięcia wskazanych problemów. Preferowana jest odizolowana architektura danych, ale jej uruchomienie musi pozostać w limicie 0 zł; jeśli nie da się tego osiągnąć bez opłat, wdrożenie należy wstrzymać.

## Zalecane działania naprawcze

1. Przeanalizować definicje i ciało wszystkich 25 funkcji SECURITY DEFINER wskazanych przez Advisor; ustalić zamierzony dostęp, sprawdzić kontrole `auth.uid()`/ról, search_path i walidację parametrów.
2. Odebrać EXECUTE rolom `anon` i/lub `authenticated` tam, gdzie nie jest konieczne; nie zmieniać hurtowo bez przeglądu zależności i testów.
3. Włączyć ochronę przed hasłami ujawnionymi w wyciekach.
4. Przejrzeć 5 tabel RLS, ich GRANT-y i zamierzony dostęp; dodać polityki tylko na podstawie modelu uprawnień.
5. Zaprojektować osobny, minimalny model danych modułu, bez udostępniania sekretów administracyjnych w przeglądarce.
6. Wymusić sprawdzanie autoryzacji po stronie serwera, testy izolacji użytkowników i moderatorów, MFA dla moderatorów oraz dziennik audytowy.
7. Przed pilotażem wykonać testy negatywne dostępu, przegląd retencji/usuwania danych i zatwierdzić procedury ochrony uczestników przez odpowiedzialnego dorosłego administratora.

## Źródła techniczne

- [Supabase: Public Can Execute SECURITY DEFINER Function](https://supabase.com/docs/guides/database/database-linter?lint=0028_anon_security_definer_function_executable)
- [Supabase: Signed-In Users Can Execute SECURITY DEFINER Function](https://supabase.com/docs/guides/database/database-linter?lint=0029_authenticated_security_definer_function_executable)
- [Supabase: RLS Enabled No Policy](https://supabase.com/docs/guides/database/database-linter?lint=0008_rls_enabled_no_policy)
- [Supabase: Password strength and leaked password protection](https://supabase.com/docs/guides/auth/password-security#password-strength-and-leaked-password-protection)

**Uwaga:** audyt był tylko odczytowy. Nie zmieniono ustawień Auth, funkcji, grantów, polityk RLS ani danych w bazie.
