# LOVE Story — panel zgód i przypisywania grup wiekowych

**Status: specyfikacja i makieta. Brak połączenia z produkcyjną bazą.**

## Wymagany przepływ

1. Nowe konto nie ma dostępu do czatu (pending_approval).
2. Zgoda rodzica/opiekuna jest pozyskiwana i sprawdzana według zatwierdzonej procedury.
3. Uprawniony administrator otwiera kolejkę oczekujących.
4. Administrator przypisuje grupę 13–15 lub 16–17 lat. Grupa nie pochodzi z edytowalnego profilu ani user_metadata.
5. Administrator zatwierdza dostęp. Dopiero wtedy konto może rozpocząć rozmowę z zaakceptowanym znajomym z tej samej grupy.
6. Cofnięcie zgody lub wykrycie nieprawidłowości wyłącza możliwość nowych rozmów i wysyłania wiadomości. Wcześniejsze treści podlegają odrębnej, zatwierdzonej polityce retencji i moderacji.

## Minimalny model danych do zaprojektowania

W prywatnym schemacie, niedostępnym przez Data API:
- user_id — konto, którego dotyczy decyzja;
- approval_status — pending, approved, revoked;
- age_band — 13_15 lub 16_17, ustawiane wyłącznie przez administratora;
- guardian_consent_status — not_received, received_pending_review, verified, withdrawn;
- verified_at, approved_by, updated_at;
- consent_method lub identyfikator procesu weryfikacji, bez przechowywania nadmiarowych dokumentów i danych opiekuna;
- dziennik audytowy: kto, kiedy, dla jakiego konta, jaka była poprzednia i nowa decyzja oraz powód kategorii.

Nie przechowywać skanów dokumentów, numerów dokumentów ani zbędnych danych rodzica w tabeli kwalifikacji. Określić retencję i dostęp do ewentualnych dowodów zgody w osobnej procedurze.

## Panel administratora

Makieta: panel-administracyjny-zgody-chat.html.

Docelowe funkcje:
- kolejka kont oczekujących na weryfikację;
- status zgody i data weryfikacji;
- wybór grupy wiekowej przez administratora;
- zatwierdzenie, cofnięcie lub zawieszenie dostępu;
- historia decyzji i dziennik audytowy;
- filtrowanie po statusie, bez publicznego wyszukiwania kont.

## Wymagania bezpieczeństwa

- Panel wymaga osobnego logowania i autoryzacji roli administratora po stronie serwera. Ukrycie przycisku w HTML nie jest zabezpieczeniem.
- Rola administratora musi pochodzić z zaufanego źródła zarządzanego przez administratora, np. app_metadata lub serwerowej tabeli ról; nigdy z user_metadata ustawianego przez użytkownika.
- Zmiana grupy, zatwierdzenie i cofnięcie zgody muszą być wykonywane przez serwerowy endpoint/RPC z kontrolą roli, walidacją i audytem. Nie dawać zwykłym użytkownikom UPDATE/INSERT do tabeli kwalifikacji.
- Wszystkie rozmowy i wiadomości muszą sprawdzać aktualny status, grupę obu osób, zaakceptowaną znajomość i blokady po stronie serwera.
- Cofnięcie zgody musi natychmiast uniemożliwić wysyłanie wiadomości, nawet jeśli użytkownik ma starą sesję.
- Testy obejmują próbę wywołania endpointu przez zwykłe konto, podmianę identyfikatora konta, zmianę grupy przez klienta, odwołanie zgody i konta z różnych grup.
- Nie wystawiać tabel kwalifikacji ani dziennika audytowego przez publiczny Data API.

## Warunki przed produkcją

Wymagany jest dorosły administrator, który zatwierdzi procedurę zgód, weryfikację wieku, zasady prywatności, retencję, moderację i incydenty. Trzeba również przejrzeć obecny szkic SQL: istniejące funkcje SECURITY DEFINER wymagają szczególnej kontroli uprawnień i właściciela; nie należy ich uruchamiać bez audytu. Najpierw testy na osobnym projekcie Supabase z fikcyjnymi kontami, potem niezależny odbiór bezpieczeństwa.
