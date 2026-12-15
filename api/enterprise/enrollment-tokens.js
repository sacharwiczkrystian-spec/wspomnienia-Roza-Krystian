import { androidManagementRequest, authorized, config, sendError } from "./_google.js";

export default async function handler(req, res) {
  if (req.method !== "POST" && req.method !== "DELETE") {
    res.setHeader("Allow", "POST, DELETE");
    return res.status(405).json({ error: "Method not allowed" });
  }
  if (!authorized(req)) return res.status(401).json({ error: "Unauthorized" });

  try {
    const { enterpriseId, policyName } = config();
    const enterprisePath = `enterprises/${encodeURIComponent(enterpriseId)}`;

    if (req.method === "POST") {
      // Only a short-lived, single-use corporate enrollment token is issued.
      const result = await androidManagementRequest(`${enterprisePath}/enrollmentTokens`, {
        method: "POST",
        body: {
          policyName,
          duration: "3600s",
          oneTimeOnly: true,
          allowPersonalUsage: "PERSONAL_USAGE_DISALLOWED"
        }
      });
      return res.status(201).json({
        name: result.name,
        value: result.value,
        qrCode: result.qrCode,
        expirationTimestamp: result.expirationTimestamp,
        message: "Token issued by Google Android Management API. Treat it as a secret."
      });
    }

    const tokenName = req.body?.name;
    const prefix = `${enterprisePath}/enrollmentTokens/`;
    if (typeof tokenName !== "string" || !tokenName.startsWith(prefix) || tokenName.includes("..")) {
      return res.status(400).json({ error: "A valid enrollment token resource name is required" });
    }
    await androidManagementRequest(tokenName, { method: "DELETE" });
    return res.status(200).json({ deleted: true });
  } catch (error) {
    return sendError(res, error);
  }
}
