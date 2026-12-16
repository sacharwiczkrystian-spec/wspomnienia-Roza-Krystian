/**
 * LOVE Story Chat — klient MVP (ES module).
 *
 * Wymaga zatwierdzonej migracji docs/love-story-chat-backend-review-only.sql.
 * Nie używa service_role. Przekaż istniejący klient supabase-js (publishable key).
 * Moduł nie jest jeszcze podłączony do love-story-chat.html.
 */

const MAX_MESSAGE_LENGTH = 2000;

async function currentUserId(supabase) {
  const { data, error } = await supabase.auth.getUser();
  if (error) throw error;
  if (!data.user) throw new Error("Zaloguj się ponownie.");
  return data.user.id;
}

/** Zwraca wyłącznie ID osób z zaakceptowanym zaproszeniem. */
export async function listAcceptedFriendIds(supabase) {
  const userId = await currentUserId(supabase);
  const { data, error } = await supabase
    .from("friend_requests")
    .select("id, from_user, to_user")
    .eq("status", "accepted");

  if (error) throw error;

  const unique = new Map();
  for (const row of data ?? []) {
    const peerId = row.from_user === userId ? row.to_user
      : row.to_user === userId ? row.from_user
      : null;
    if (peerId && peerId !== userId) unique.set(peerId, row.id);
  }

  return [...unique.entries()].map(([userId, friendRequestId]) => ({
    userId,
    friendRequestId,
  }));
}

/** Tworzy lub pobiera jedną rozmowę dla zaakceptowanej pary. RLS sprawdza wiek i blokady. */
export async function startConversation(supabase, peerUserId) {
  const me = await currentUserId(supabase);
  if (!peerUserId || peerUserId === me) throw new Error("Nieprawidłowy kontakt.");

  const [user_low, user_high] = [me, peerUserId].sort();
  const lookup = () => supabase
    .from("chat_conversations")
    .select("id, user_low, user_high, created_at")
    .eq("user_low", user_low)
    .eq("user_high", user_high)
    .maybeSingle();

  const existing = await lookup();
  if (existing.error) throw existing.error;
  if (existing.data) return existing.data;

  const created = await supabase
    .from("chat_conversations")
    .insert({ user_low, user_high })
    .select("id, user_low, user_high, created_at")
    .single();

  if (!created.error) return created.data;

  // Możliwy równoczesny start rozmowy przez drugą osobę.
  if (created.error.code === "23505") {
    const retry = await lookup();
    if (!retry.error && retry.data) return retry.data;
  }

  // Błąd RLS może oznaczać brak akceptacji, zatwierdzenia, zgodności wieku lub blokadę.
  throw new Error("Nie można rozpocząć tej rozmowy. Sprawdź, czy kontakt jest zaakceptowany i dostępny.");
}

export async function listConversations(supabase, limit = 100) {
  const me = await currentUserId(supabase);
  const { data, error } = await supabase
    .from("chat_conversations")
    .select("id, user_low, user_high, created_at")
    .order("created_at", { ascending: false })
    .limit(Math.min(Math.max(limit, 1), 100));

  if (error) throw error;
  return (data ?? []).map(row => ({
    ...row,
    peerUserId: row.user_low === me ? row.user_high : row.user_low,
  }));
}

export async function loadMessages(supabase, conversationId, limit = 100) {
  if (!conversationId) throw new Error("Brak identyfikatora rozmowy.");
  const { data, error } = await supabase
    .from("chat_messages")
    .select("id, conversation_id, sender_id, body, created_at")
    .eq("conversation_id", conversationId)
    .order("created_at", { ascending: true })
    .limit(Math.min(Math.max(limit, 1), 100));

  if (error) throw error;
  return data ?? [];
}

export async function sendMessage(supabase, conversationId, rawBody) {
  const body = String(rawBody ?? "").trim();
  if (!conversationId) throw new Error("Brak rozmowy.");
  if (!body || body.length > MAX_MESSAGE_LENGTH) {
    throw new Error("Wiadomość musi mieć od 1 do 2000 znaków.");
  }

  const sender_id = await currentUserId(supabase);
  const { data, error } = await supabase
    .from("chat_messages")
    .insert({ conversation_id: conversationId, sender_id, body })
    .select("id, conversation_id, sender_id, body, created_at")
    .single();

  if (error) throw error;
  return data;
}

/** Subskrypcja zdarzeń INSERT. Uprawnienia do odbioru kontroluje RLS. */
export function subscribeToMessages(supabase, conversationId, onMessage, onStatus) {
  if (!conversationId || typeof onMessage !== "function") {
    throw new Error("Brak rozmowy lub funkcji odbioru wiadomości.");
  }

  const channel = supabase
    .channel("chat-messages-" + conversationId)
    .on(
      "postgres_changes",
      {
        event: "INSERT",
        schema: "public",
        table: "chat_messages",
        filter: "conversation_id=eq." + conversationId,
      },
      payload => onMessage(payload.new),
    )
    .subscribe(status => {
      if (typeof onStatus === "function") onStatus(status);
    });

  return () => supabase.removeChannel(channel);
}

export async function blockUser(supabase, blockedUserId) {
  const blocker_id = await currentUserId(supabase);
  if (!blockedUserId || blockedUserId === blocker_id) {
    throw new Error("Nieprawidłowy użytkownik.");
  }

  const { error } = await supabase
    .from("chat_blocks")
    .insert({ blocker_id, blocked_id: blockedUserId });

  if (error && error.code !== "23505") throw error;
}

export async function reportMessage(
  supabase,
  { conversationId, reportedUserId, messageId = null, reasonCode, details = "" },
) {
  const reporter_id = await currentUserId(supabase);
  const allowedReasons = new Set([
    "bullying", "harassment", "unsafe_contact", "spam", "other",
  ]);

  if (!conversationId || !reportedUserId || reportedUserId === reporter_id) {
    throw new Error("Nieprawidłowe zgłoszenie.");
  }
  if (!allowedReasons.has(reasonCode)) throw new Error("Wybierz prawidłowy powód zgłoszenia.");

  const { error } = await supabase.from("chat_reports").insert({
    conversation_id: conversationId,
    message_id: messageId,
    reporter_id,
    reported_user_id: reportedUserId,
    reason_code: reasonCode,
    details: String(details).trim().slice(0, 1000) || null,
  });

  if (error) throw error;
}

/** Lista identyfikatorów kont zablokowanych przez zalogowanego użytkownika. */
export async function listBlockedUserIds(supabase) {
  const blocker_id = await currentUserId(supabase);
  const { data, error } = await supabase
    .from("chat_blocks")
    .select("blocked_id, created_at")
    .eq("blocker_id", blocker_id)
    .order("created_at", { ascending: false });

  if (error) throw error;
  return (data ?? []).map(row => row.blocked_id);
}

/** Usuwa wyłącznie blokadę ustawioną przez zalogowanego użytkownika. */
export async function unblockUser(supabase, blockedUserId) {
  const blocker_id = await currentUserId(supabase);
  if (!blockedUserId || blockedUserId === blocker_id) {
    throw new Error("Nieprawidłowy użytkownik.");
  }

  const { error } = await supabase
    .from("chat_blocks")
    .delete()
    .eq("blocker_id", blocker_id)
    .eq("blocked_id", blockedUserId);

  if (error) throw error;
}
