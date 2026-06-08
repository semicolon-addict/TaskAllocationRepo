# Threat Model

High-value assets include personal/employment data, settlement status, released documents, passwords/
keys, audit history, addresses, proof of delivery and provider credentials.

Threats: IDOR, cross-tenant access, excessive admin privilege, stolen former-employee credentials,
malicious upload, template/PDF injection, webhook replay, duplicate operations, secret leakage, audit
tampering, forwarded links, dependency compromise and unsafe export.

Mitigate with deny-by-default object policy, RLS/runtime-role separation, reauthentication,
short-lived links, scanning, isolated generation, replay controls, idempotency, append-only audit,
CSP/encoding, dependency review and export permissions/watermarking.
