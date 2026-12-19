/**
 * LOVE Story — prywatne zaproszenia kodem.
 * Draft: wymaga migracji SQL z pliku friend-invite-review-only.sql.
 * Kod zaproszenia jest jednorazowy, losowy i ważny 24 godziny.
 */
async function requireSignedIn(supabase) {
  const { data: { user }, error } = await supabase.auth.getUser();
  if (error) throw error;
  if (!user) throw new Error("Zaloguj się ponownie.");
  return user.id;
}

export async function createPrivateFriendInvite(supabase) {
  await requireSignedIn(supabase);
  const { data, error } = await supabase.rpc("friend_invite_create");
  if (error) throw error;
  if (typeof data !== "string" || !/^[a-f0-9]{64}$/.test(data)) {
    throw new Error("Nie udało się utworzyć zaproszenia.");
  }
  return data;
}

export async function redeemPrivateFriendInvite(supabase, rawCode) {
  await requireSignedIn(supabase);
  const code = String(rawCode ?? "").trim().toLowerCase().replace(/[\s-]/g, "");
  if (!/^[a-f0-9]{64}$/.test(code)) {
    throw new Error("Wpisz poprawny kod zaproszenia.");
  }
  const { data, error } = await supabase.rpc("friend_invite_redeem", {
    p_code: code
  });
  if (error) throw error;

  if (data === "request_sent") return { status: data };
  if (data === "already_connected") return { status: data };
  // Nie ujawniamy, czy kod istnieje, wygasł, został użyty, czy limit prób został osiągnięty.
  if (data === "invalid_or_rate_limited") {
    throw new Error("Kod jest nieprawidłowy, wygasł lub nie można go teraz użyć.");
  }
  throw new Error("Nie udało się zrealizować zaproszenia.");
}
