# Grupa Wsparcia LOVE Story — checklista przed pilotażem

**Status: lista kontrolna; żaden punkt nie jest automatycznie uznany za spełniony.**

## Odpowiedzialność i zgodność
- [ ] Dorosły właściciel usługi i administrator zostali formalnie wyznaczeni.
- [ ] Ustalono podmiot odpowiedzialny za dane, procesorów i zakres odpowiedzialności.
- [ ] Prawnik ocenił wymogi polskie i unijne, w tym zasady dotyczące małoletnich, zgód i obowiązków informacyjnych.
- [ ] Osoba ds. ochrony danych oceniła podstawę przetwarzania, minimalizację, retencję i potrzebę DPIA.
- [ ] Zatwierdzono regulamin, politykę prywatności, zasady usuwania danych i procedurę skarg.

## Ochrona małoletnich
- [ ] Wyznaczono lidera ochrony małoletnich i zastępcę.
- [ ] Zatwierdzono zasady weryfikacji wieku i wymaganych zgód opiekunów.
- [ ] Zweryfikowano moderatorów i ich przeszkolenie zgodnie z prawem.
- [ ] Zatwierdzono separację 13–15, 16–17 i 18+ na poziomie serwera, nie tylko interfejsu.
- [ ] Zakazano prywatnych wiadomości i udostępniania danych kontaktowych w MVP.
- [ ] Zatwierdzono procedurę pilnego przekazywania spraw i dyżury.

## Bezpieczeństwo techniczne
- [ ] Utworzono osobny projekt Supabase w regionie UE po akceptacji kosztu przez uprawnionego dorosłego.
- [ ] Włączono MFA dla administratorów i moderatorów.
- [ ] Zatwierdzono model ról po stronie serwera; brak autoryzacji opartej na user_metadata.
- [ ] RLS włączono na wszystkich tabelach i zweryfikowano polityki dla każdego typu operacji.
- [ ] Potwierdzono brak dostępu anon i brak dostępu między grupami wiekowymi.
- [ ] Sprawdzono logi, kopie zapasowe, retencję, usuwanie i procedurę odtwarzania.
- [ ] Wykonano niezależny przegląd bezpieczeństwa i testy penetracyjne adekwatne do ryzyka.
- [ ] Potwierdzono, że żaden sekret serwerowy nie trafia do przeglądarki.

## Operacje
- [ ] Panel moderatora ma działające uwierzytelnianie, MFA i ograniczenia ról.
- [ ] Kolejka zgłoszeń, audyt i eskalacja działają i zostały przetestowane.
- [ ] Moderatorzy przeszli szkolenie i ćwiczenia procedur.
- [ ] Istnieje plan awarii, naruszeń danych i czasowego wyłączenia usługi.
- [ ] Przeprowadzono pilotaż wewnętrzny na fikcyjnych danych, bez prawdziwych uczestników.
- [ ] Dorosły administrator i właściwi specjaliści podpisali protokół odbioru.

## Decyzja
Jeśli choć jeden punkt krytyczny pozostaje niezaznaczony, rejestracja i dołączanie do grup pozostają wyłączone. Pierwszy pilotaż powinien być mały, zaproszeniowy, monitorowany i możliwy do natychmiastowego wstrzymania.
