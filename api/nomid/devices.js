const SUPABASE_URL = "https://khggputlakhupiypybic.supabase.co";
const SUPABASE_PUBLIC_KEY = "sb_publishable_NKmlxY9hjAVDeSD4FEhZhQ_8_AOunOe";
const NOMID_BASE = "https://api.nomid.tech/emm/api/v1";

function json(res, status, body) {
  res.setHeader("Cache-Control", "no-store");
  res.setHeader("Content-Type", "application/json; charset=utf-8");
  return res.status(status).json(body);
}

async function readJson(response) {
  return response.json().catch(() => ({}));
}

function findPolicyReference(managedDevice) {
  if (!managedDevice || typeof managedDevice !== "object") return null;
  return managedDevice.policyName ||
    managedDevice.policyPath ||
    managedDevice.policy?.pathName ||
    managedDevice.policy?.displayName ||
    managedDevice.policy?.name ||
    null;
}

export default async function handler(req, res) {
  if (req.method !== "GET") {
    res.setHeader("Allow", "GET");
    return json(res, 405, { error: "Method not allowed" });
  }

  const authorization = req.headers.authorization || "";
  const accessToken = authorization.startsWith("Bearer ")
    ? authorization.slice(7).trim()
    : "";
  if (!accessToken) return json(res, 401, { error: "Zaloguj się ponownie." });

  try {
    // Verify the Supabase access token with Supabase Auth.
    const authResponse = await fetch(`${SUPABASE_URL}/auth/v1/user`, {
      headers: {
        apikey: SUPABASE_PUBLIC_KEY,
        Authorization: `Bearer ${accessToken}`
      }
    });
    if (!authResponse.ok) return json(res, 401, { error: "Sesja administratora jest nieważna." });
    const authUser = await readJson(authResponse);
    if (!authUser?.id) return json(res, 401, { error: "Nie udało się potwierdzić sesji." });

    // Check admin_users using the authenticated user's JWT, so Supabase RLS still applies.
    const adminUrl = new URL(`${SUPABASE_URL}/rest/v1/admin_users`);
    adminUrl.searchParams.set("select", "user_id");
    adminUrl.searchParams.set("user_id", `eq.${authUser.id}`);
    adminUrl.searchParams.set("limit", "1");
    const adminResponse = await fetch(adminUrl, {
      headers: {
        apikey: SUPABASE_PUBLIC_KEY,
        Authorization: `Bearer ${accessToken}`
      }
    });
    if (!adminResponse.ok) {
      return json(res, 403, { error: "Nie można potwierdzić uprawnień administratora." });
    }
    const adminRows = await readJson(adminResponse);
    if (!Array.isArray(adminRows) || adminRows.length === 0) {
      return json(res, 403, { error: "To konto nie ma uprawnień administratora." });
    }

    const nomidKey = process.env.NOMID_API_KEY;
    if (!nomidKey) return json(res, 503, { error: "Brak konfiguracji połączenia z Nomid." });

    // Read-only request. The endpoint never calls provisioning or device-command routes.
    const assetsResponse = await fetch(`${NOMID_BASE}/assets?page=0&size=100`, {
      headers: { "X-API-Key": nomidKey, Accept: "application/json" }
    });
    if (!assetsResponse.ok) {
      return json(res, assetsResponse.status === 401 || assetsResponse.status === 403 ? 502 : 502, {
        error: "Nomid nie udostępnił listy urządzeń. Sprawdź klucz i uprawnienie DEVICES_READ."
      });
    }
    const assetPage = await readJson(assetsResponse);
    const allAssets = Array.isArray(assetPage?.content) ? assetPage.content : [];
    const totalPages = Number(assetPage?.totalPages || 1);
    if (totalPages > 1) {
      return json(res, 409, {
        error: "Konto Nomid zawiera więcej urządzeń niż mieści się w pierwszej stronie. Wymagane jest zawężenie po stronie administratora."
      });
    }

    // Only return a device whose specifications identify it as Redmi A5.
    const matches = allAssets.filter(asset =>
      JSON.stringify(asset?.specifications || {}).toLowerCase().includes("redmi a5")
    );

    if (matches.length === 0) {
      return json(res, 200, {
        device: null,
        message: "Nie znaleziono Redmi A5. Telefon może jeszcze nie być zarejestrowany w Nomid."
      });
    }
    if (matches.length !== 1) {
      return json(res, 409, {
        error: "Znaleziono więcej niż jeden Redmi A5. Dla bezpieczeństwa nie wyświetlam żadnego urządzenia."
      });
    }

    const asset = matches[0];
    const policyReference = findPolicyReference(asset.managedDevice);
    let policy = null;

    // Policy metadata is read-only and only used to resolve this device's assigned policy.
    if (policyReference) {
      const policiesResponse = await fetch(`${NOMID_BASE}/policies`, {
        headers: { "X-API-Key": nomidKey, Accept: "application/json" }
      });
      if (policiesResponse.ok) {
        const policiesPayload = await readJson(policiesResponse);
        const policies = Array.isArray(policiesPayload)
          ? policiesPayload
          : Array.isArray(policiesPayload?.content) ? policiesPayload.content : [];
        const match = policies.find(item =>
          item?.pathName === policyReference ||
          item?.displayName === policyReference ||
          item?.pathName?.endsWith(`/${policyReference}`)
        );
        if (match) policy = match.displayName || match.pathName || null;
      }
    }

    return json(res, 200, {
      device: {
        model: "Redmi A5",
        status: typeof asset.status === "string" ? asset.status : "UNKNOWN",
        syncedAt: asset.syncedAt || null,
        enrolled: Boolean(asset.managedDevice),
        policy
      },
      message: "Odczyt zakończony. Nie wykonano żadnych zmian na urządzeniu."
    });
  } catch {
    return json(res, 500, { error: "Wystąpił błąd połączenia. Szczegóły techniczne nie zostały ujawnione." });
  }
}
