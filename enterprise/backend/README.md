# LOVE Story Enterprise backend (Vercel)

This folder contains a server-side integration skeleton for Google Android Management API. It does not work until an authorized adult organization administrator completes Google's enrollment and configures the secrets below.

## Endpoints

- `POST /api/enterprise/enrollment-tokens` — asks Google to issue a one-time token with a one-hour lifetime, tied to the configured policy.
- `DELETE /api/enterprise/enrollment-tokens` with JSON `{"name":"enterprises/.../enrollmentTokens/..."}` — asks Google to revoke that token.

Both endpoints require `Authorization: Bearer <ENTERPRISE_ADMIN_TOKEN>`. Never put this value in browser code or a public repository.

## Vercel environment variables

Set these only in the Vercel project's server-side environment settings:

- `ANDROID_ENTERPRISE_ID` — resource ID of the enterprise created through Google's approved Android Management API flow.
- `ANDROID_ENTERPRISE_POLICY_NAME` — full resource name of an existing policy, e.g. `enterprises/ENTERPRISE_ID/policies/POLICY_ID`.
- `GOOGLE_SERVICE_ACCOUNT_JSON` — complete service-account JSON for an identity authorized to call Android Management API for this enterprise. Store as a secret.
- `ENTERPRISE_ADMIN_TOKEN` — long random admin secret, generated and stored outside source control.

Do not commit any real values. Do not send secrets in chat.

## Before production

1. An authorized adult representative must complete Google's current Android Management API/Android Enterprise eligibility and enrollment requirements.
2. Create and test the enterprise and a least-privilege policy using Google's official instructions.
3. Grant the service identity only the required access. Keep its private key server-side and rotate it if exposed.
4. Configure all four Vercel environment variables and deploy the project.
5. Test using a dedicated test device owned or explicitly authorized by the organization. Fully managed provisioning may factory-reset the device and gives the organization extensive control.
6. Add administrator identity, role-based access, audit logging, rate limiting, alerting, and secure token display/storage before inviting other administrators. The bearer secret in this starter is a bootstrap gate, not a complete multi-user admin system.

## Important limitations

- These endpoints issue/revoke Google enrollment tokens; they do not create an enterprise, create policies, provision devices, or build/install the LOVE Story Android app.
- A token is a sensitive credential. Show it only to an authorized administrator over HTTPS, never log it, and do not store it in browser local storage.
- A fully managed device enrollment affects the entire device. Get informed consent and explain management capabilities before enrollment.
- Do not use this service to enroll devices without the owner's permission.

Official docs: https://developers.google.com/android/management
