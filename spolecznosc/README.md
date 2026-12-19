# LOVE Story — prywatne zaproszenia kodem (projekt)

## Zawartość
- `love-story-private-invites.js` — klientowe wywołania dwóch RPC.
- `love-story-private-invites-ui.html` — fragment interfejsu i obsługi zdarzeń do scalenia z istniejącym `love-story-chat.html`.
- `friend-invite-review-only.sql` — szkic tabel i funkcji RPC.

## Założenia
Zamiast wyszukiwania dowolnych profili użytkownik tworzy prywatny, jednorazowy kod o wysokiej losowości. Przekazuje go osobiście znanej osobie. Kod wygasa po 24 godzinach. Serwer ponownie sprawdza zatwierdzenie obu kont, zgodę opiekuna, tę samą grupę wiekową oraz blokady. Po użyciu kod jest zużywany, a odbiorca nadal musi zaakceptować standardowe zaproszenie.

## Integracja
1. Nie zastępuj całego `love-story-chat.html`; scal fragment HTML w sekcji sidebar.
2. Dodaj import z `love-story-private-invites.js` do istniejącego importu modułowego.
3. Dodaj obsługę przycisków wewnątrz istniejącego modułu po utworzeniu klienta `sb`.
4. SQL jest wyłącznie szkicem do review. Nie uruchamiaj go w produkcji.
5. Najpierw przygotuj odizolowane staging z fikcyjnymi kontami i wykonaj testy negatywne.

## Ograniczenia i ryzyka wymagające review
- Szkic zakłada kolumny `friend_requests(from_user, to_user, status)` oraz istniejące tabele `chat_blocks` i `love_story_private.chat_access_eligibility`.
- Trzeba zweryfikować unikalne ograniczenia `friend_requests` i obsługę wyścigów przy równoczesnym użyciu kodu.
- Trzeba sprawdzić, czy `gen_random_uuid()` jest dostępne w środowisku Supabase.
- Przed użyciem należy dodać testy integracyjne, testy RLS, retencję kodów i prób oraz przegląd moderatora.
- Nie wykonano migracji, commita, PR ani wdrożenia. Kod nie został uruchomiony ani przetestowany z bazą.

## Bezpieczeństwo
Nie publikuj kodu w otwartych miejscach. Nie udostępniaj w interfejsie profili, imion ani nicków przed akceptacją zaproszenia. Nie używaj klucza `service_role` w przeglądarce.
