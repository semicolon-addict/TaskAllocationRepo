# Signing Provider Decision and Contract

## Primary provider

Use **Leegality** as the first India-focused production adapter, subject to procurement and security
validation. The domain depends only on `SignatureAdapter`; a controlled manual-signing adapter is
required and another provider can be added without changing document state.

## Flow

1. Document version reaches Approved and its SHA-256 is frozen.
2. ClosureOS uploads or references the exact PDF and creates an envelope using a stable merchant
   reference.
3. Provider returns envelope ID and signing links.
4. ClosureOS stores only necessary provider identifiers and sanitized status.
5. Webhook updates are persisted, verified and reconciled through status API.
6. On Signed, ClosureOS downloads the signed PDF and completion certificate.
7. It verifies file type, expected envelope, hash policy and signer completion.
8. The signed artifact becomes a new immutable document version; the unsigned approved version remains
   preserved.
9. Release still requires ClosureOS authorization; provider completion does not automatically expose
   the document.

## Failure and fallback

Ambiguous creation is reconciled by merchant reference. Expired/declined envelopes create an
exception. Manual signing requires a document controller upload, signer identity evidence, dual
approval and reason.
