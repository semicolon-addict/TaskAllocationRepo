# Session, Token and Closure Policy

## Browser tokens

Use Authorization Code with PKCE. Store tokens in secure, HttpOnly, SameSite cookies through a
backend-for-frontend session, not local storage. Rotate session identifiers after authentication and
step-up.

## Revocation

Identity disable, suspected compromise, high-risk role change or case closure updates Keycloak
not-before/session state and terminates active sessions. The API also checks local identity status for
sensitive commands so revocation does not depend only on token expiry.

## Former employee after case closure

1. Closing the case revokes all current former-employee sessions immediately.
2. If the organisation's document-grace policy is enabled, the identity receives
   `former-employee-grace` and may log in again read-only for **90 days**.
3. Grace access includes only released employee-visible documents, acknowledgements and delivery
   tracking; no task submission, disputes or personal-data edits.
4. At grace expiry, disable the identity and revoke sessions.
5. A reopened case requires an authorised command that restores `former-employee-active` and sends a
   new notification. Old sessions are never reactivated.

## Step-up

Protected-copy password reveal, Restricted download, bank-detail view, document release and
break-glass require fresh MFA within five minutes.
