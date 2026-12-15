import crypto from "node:crypto";

const GOOGLE_TOKEN_URL = "https://oauth2.googleapis.com/token";
const SCOPE = "https://www.googleapis.com/auth/androidmanagement";

function required(name) {
  const value = process.env[name];
  if (!value) throw new Error(`Missing server configuration: ${name}`);
  return value;
}

function base64url(value) {
  return Buffer.from(value).toString("base64url");
}

export function config() {
  const enterpriseId = required("ANDROID_ENTERPRISE_ID");
  const policyName = required("ANDROID_ENTERPRISE_POLICY_NAME");
  const serviceAccount = JSON.parse(required("GOOGLE_SERVICE_ACCOUNT_JSON"));
  if (!serviceAccount.client_email || !serviceAccount.private_key) {
    throw new Error("Service account JSON is missing client_email or private_key");
  }
  return { enterpriseId, policyName, serviceAccount };
}

export function authorized(req) {
  const expected = process.env.ENTERPRISE_ADMIN_TOKEN;
  const header = req.headers.authorization || "";
  if (!expected || !header.startsWith("Bearer ")) return false;
  const supplied = Buffer.from(header.slice(7));
  const target = Buffer.from(expected);
  return supplied.length === target.length && crypto.timingSafeEqual(supplied, target);
}

async function googleAccessToken(serviceAccount) {
  const now = Math.floor(Date.now() / 1000);
  const claims = {
    iss: serviceAccount.client_email,
    scope: SCOPE,
    aud: GOOGLE_TOKEN_URL,
    iat: now,
    exp: now + 3600
  };
  const unsigned = `${base64url(JSON.stringify({ alg: "RS256", typ: "JWT" }))}.${base64url(JSON.stringify(claims))}`;
  const signer = crypto.createSign("RSA-SHA256");
  signer.update(unsigned);
  signer.end();
  const assertion = `${unsigned}.${signer.sign(serviceAccount.private_key).toString("base64url")}`;

  const response = await fetch(GOOGLE_TOKEN_URL, {
    method: "POST",
    headers: { "content-type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion
    })
  });
  const data = await response.json();
  if (!response.ok || !data.access_token) {
    throw new Error("Google OAuth token exchange failed");
  }
  return data.access_token;
}

export async function androidManagementRequest(path, { method = "GET", body } = {}) {
  const { serviceAccount } = config();
  const accessToken = await googleAccessToken(serviceAccount);
  const response = await fetch(`https://androidmanagement.googleapis.com/v1/${path}`, {
    method,
    headers: {
      authorization: `Bearer ${accessToken}`,
      "content-type": "application/json"
    },
    ...(body ? { body: JSON.stringify(body) } : {})
  });
  const data = await response.json().catch(() => ({}));
  if (!response.ok) {
    const error = new Error(data?.error?.message || "Android Management API request failed");
    error.status = response.status;
    throw error;
  }
  return data;
}

export function sendError(res, error) {
  const status = Number.isInteger(error.status) && error.status >= 400 && error.status < 600 ? error.status : 500;
  // Never return credentials, JWT assertions, access tokens, or private keys to clients.
  res.status(status).json({
    error: status === 500 ? "Server configuration or Google API error" : error.message
  });
}
