/**
 * LOVE Story Chat — Supabase client service.
 * Requires the reviewed SQL drafts in docs/. Never use service_role in this module.
 */
const MAX_MESSAGE_LENGTH = 2000;
async function currentUserId(supabase) {
  const { data: { user }, error } = await supabase.auth.getUser();
  if (error) throw error;
  if (!user) throw new Error("Zaloguj się ponownie.");
  return user.id;
}
export async function getMyChatAccess(supabase) {
  await currentUserId(supabase);
  const { data, error } = await supabase.rpc("chat_access_my_status");
  if (error) throw error;
  return data?.[0] ?? { status: "not_requested", age_band: null };
}
export async function requestChatAccess(supabase) {
  await currentUserId(supabase);
  const { data, error } = await supabase.rpc("chat_access_request");
  if (error) throw error;
  return data;
}
/** Only accepted friendships are considered; no public stranger discovery. */
export async function listAcceptedFriends(supabase) {
  const me = await currentUserId(supabase);
  const { data, error } = await supabase.from("friend_requests")
    .select("id,from_user,to_user").eq("status","accepted");
  if (error) throw error;
  const peers = [...new Set((data ?? []).map(r =>
    r.from_user === me ? r.to_user : r.to_user === me ? r.from_user : null
  ).filter(Boolean))];
  if (!peers.length) return [];
  const { data: profiles, error: profileError } = await supabase.from("profiles")
    .select("id,full_name,username,avatar_path").in("id",peers);
  if (profileError) throw profileError;
  const byId = new Map((profiles ?? []).map(p => [p.id,p]));
  return peers.map(id => ({ userId:id, ...(byId.get(id) ?? {full_name:"Znajomy"}) }));
}
export async function startConversation(supabase, peerUserId) {
  const me = await currentUserId(supabase);
  if (!peerUserId || peerUserId === me) throw new Error("Nieprawidłowy kontakt.");
  const [user_low,user_high] = [me,peerUserId].sort();
  const lookup = () => supabase.from("chat_conversations").select("id,user_low,user_high,created_at")
    .eq("user_low",user_low).eq("user_high",user_high).maybeSingle();
  const existing = await lookup();
  if (existing.error) throw existing.error;
  if (existing.data) return existing.data;
  const created = await supabase.from("chat_conversations").insert({user_low,user_high})
    .select("id,user_low,user_high,created_at").single();
  if (!created.error) return created.data;
  if (created.error.code === "23505") {
    const retry = await lookup();
    if (!retry.error && retry.data) return retry.data;
  }
  throw new Error("Nie można rozpocząć rozmowy. Sprawdź zgodę administratora, grupę wiekową, zaakceptowaną znajomość i blokady.");
}
export async function listConversations(supabase,limit=100) {
  const me=await currentUserId(supabase);
  const {data,error}=await supabase.from("chat_conversations")
    .select("id,user_low,user_high,created_at").order("created_at",{ascending:false})
    .limit(Math.min(Math.max(limit,1),100));
  if(error) throw error;
  return (data??[]).map(r=>({...r,peerUserId:r.user_low===me?r.user_high:r.user_low}));
}
export async function loadMessages(supabase,conversationId,limit=100) {
  if(!conversationId) throw new Error("Brak identyfikatora rozmowy.");
  const {data,error}=await supabase.from("chat_messages")
    .select("id,conversation_id,sender_id,body,created_at")
    .eq("conversation_id",conversationId).order("created_at",{ascending:true})
    .limit(Math.min(Math.max(limit,1),100));
  if(error) throw error;
  return data??[];
}
export async function sendMessage(supabase,conversationId,rawBody) {
  const body=String(rawBody??"").trim();
  if(!conversationId||!body||body.length>MAX_MESSAGE_LENGTH) throw new Error("Wiadomość musi mieć od 1 do 2000 znaków.");
  const sender_id=await currentUserId(supabase);
  const {data,error}=await supabase.from("chat_messages")
    .insert({conversation_id:conversationId,sender_id,body})
    .select("id,conversation_id,sender_id,body,created_at").single();
  if(error) throw error;
  return data;
}
export function subscribeToMessages(supabase,conversationId,onMessage,onStatus) {
  if(!conversationId||typeof onMessage!=="function") throw new Error("Brak rozmowy lub funkcji odbioru.");
  const channel=supabase.channel("chat-messages-"+conversationId)
    .on("postgres_changes",{event:"INSERT",schema:"public",table:"chat_messages",filter:"conversation_id=eq."+conversationId},
      payload=>onMessage(payload.new))
    .subscribe(status=>{if(typeof onStatus==="function")onStatus(status);});
  return ()=>supabase.removeChannel(channel);
}
export async function blockUser(supabase,blockedUserId) {
  const blocker_id=await currentUserId(supabase);
  if(!blockedUserId||blockedUserId===blocker_id) throw new Error("Nieprawidłowy użytkownik.");
  const {error}=await supabase.from("chat_blocks").insert({blocker_id,blocked_id:blockedUserId});
  if(error&&error.code!=="23505") throw error;
}
export async function listBlockedUserIds(supabase) {
  const blocker_id=await currentUserId(supabase);
  const {data,error}=await supabase.from("chat_blocks").select("blocked_id")
    .eq("blocker_id",blocker_id);
  if(error) throw error;
  return (data??[]).map(r=>r.blocked_id);
}
export async function unblockUser(supabase,blockedUserId) {
  const blocker_id=await currentUserId(supabase);
  const {error}=await supabase.from("chat_blocks").delete()
    .eq("blocker_id",blocker_id).eq("blocked_id",blockedUserId);
  if(error) throw error;
}
export async function reportMessage(supabase,{conversationId,reportedUserId,messageId=null,reasonCode,details=""}) {
  const reporter_id=await currentUserId(supabase);
  const allowed=new Set(["bullying","harassment","unsafe_contact","spam","other"]);
  if(!conversationId||!reportedUserId||reportedUserId===reporter_id||!allowed.has(reasonCode))
    throw new Error("Nieprawidłowe zgłoszenie.");
  const {error}=await supabase.from("chat_reports").insert({
    conversation_id:conversationId,message_id:messageId,reporter_id,
    reported_user_id:reportedUserId,reason_code:reasonCode,
    details:String(details).trim().slice(0,1000)||null
  });
  if(error) throw error;
}


/** Incoming friend invitations visible only to their recipient via friend_requests RLS. */
export async function listIncomingFriendRequests(supabase) {
  const me = await currentUserId(supabase);
  const { data, error } = await supabase.from("friend_requests")
    .select("id,from_user,to_user,created_at").eq("to_user", me).eq("status", "pending")
    .order("created_at", { ascending: false });
  if (error) throw error;
  const senderIds = [...new Set((data ?? []).map(row => row.from_user))];
  if (!senderIds.length) return [];
  const { data: profiles, error: profileError } = await supabase.from("profiles")
    .select("id,full_name,username,avatar_path").in("id", senderIds);
  if (profileError) throw profileError;
  const byId = new Map((profiles ?? []).map(profile => [profile.id, profile]));
  return (data ?? []).map(row => ({id:row.id,userId:row.from_user,createdAt:row.created_at,...(byId.get(row.from_user) ?? {full_name:"Użytkownik LOVE Story"})}));
}

/** Only the recipient may transition their own pending invitation. RLS remains authoritative. */
export async function respondToFriendRequest(supabase, requestId, decision) {
  const me = await currentUserId(supabase);
  if (!requestId || !["accepted", "declined"].includes(decision)) throw new Error("Nieprawidłowa odpowiedź na zaproszenie.");
  const { data, error } = await supabase.from("friend_requests").update({status:decision})
    .eq("id",requestId).eq("to_user",me).eq("status","pending")
    .select("id,status,from_user,to_user").maybeSingle();
  if (error) throw error;
  if (!data) throw new Error("To zaproszenie nie jest już dostępne. Odśwież listę.");
  return data;
}
