# Protected Document Pipeline

## 1. Request and freeze

- Authorised command selects case, document type and exact template version.
- Read only approved source fields.
- Canonicalise variables and calculate `generation_input_hash`.
- Insert a Draft `document_version`, audit and `generate_document` job in one transaction.
- Idempotency key: `document-version:{version_id}:generate:{generation_input_hash}`.

## 2. Template binding

- Load the published template by immutable object version and verify its SHA-256.
- Validate variables against the template field schema.
- Reject unknown fields, missing required fields, raw HTML and unsafe URLs.
- Escape all text by default. Only allow pre-approved rich fragments through a sanitizer.

## 3. HTML and CSS render

- Render in an isolated worker with no outbound network.
- Load only bundled, approved fonts; no remote font fetching.
- Resolve logos and assets from immutable object versions.
- Apply fixed A4 page size, margins, header/footer, page numbering and overflow rules.
- Save intermediate HTML/PDF under a temporary object prefix with 24-hour lifecycle.

## 4. WeasyPrint raw PDF

- Generate raw PDF under CPU, memory and wall-clock limits.
- Reject generation when pages, dimensions, file size or render duration exceed policy.
- Parse output and verify page count, media box, embedded fonts and absence of external references.
- Store raw hash in job diagnostics; raw PDF is never released.

## 5. Official master

- For signable documents, route the raw PDF through the `SignatureAdapter`.
- Verify signed artifact and completion certificate.
- For unsigned official documents, continue after authorised approval.
- Store immutable released master in versioned object storage with SSE-KMS encryption.

## 6. Personalised watermark

Every employee-distributed Confidential or Restricted copy receives:

### Repeated diagonal watermark on every page

```text
CONFIDENTIAL • Issued to {recipient_display_name}
Case {case_number} • Copy {copy_id}
```

- rotation: 35 degrees;
- uppercase classification line;
- 30–36 pt semibold;
- opacity: 0.09 for normal pages, 0.12 over mostly blank pages;
- repeated in a 2-column staggered grid;
- never obscures signatures, QR verification or legally required fields.

### Footer on every page

```text
Copy {copy_id} • {downloaded_at_ist} • Page {page}/{pages}
Unauthorised redistribution prohibited
```

- 8 pt;
- neutral grey;
- recipient personal email is masked if included.

The watermark data is rendered from server-authoritative fields. It contains no full phone, tax ID,
address or salary value.

## 7. Password generation and qpdf protection

- Generate **24 cryptographically random bytes** using `secrets.token_urlsafe(24)`, providing 192 bits
  of source entropy.
- Never derive the password from personal data.
- Store it in Secrets Manager under a copy-scoped secret with maximum 90-day lifetime.
- Pass it to qpdf through a protected file descriptor or mode-0600 temporary file; never command-line
  arguments, environment logs or telemetry.
- Use AES-256 PDF encryption. Owner password is separately generated and never revealed.
- Validate that the output cannot open with an empty/wrong password and does open with the intended
  password.
- Viewer copy/print restrictions are optional deterrents, not security boundaries.

## 8. Hash and storage

- Calculate SHA-256 after watermark and encryption.
- Upload to private versioned object storage using SSE-KMS, object tags for organisation,
  classification, retention class, copy ID and expiry.
- Deny public ACL and cross-tenant KMS use.
- Verify object metadata and size after upload.

## 9. Atomic metadata and audit

After upload, one database transaction:

1. inserts `document_copy_events`;
2. stores object version, SHA-256 and password secret reference;
3. inserts `document_access_log` action `DOWNLOAD_REQUEST`;
4. inserts audit event;
5. marks job Succeeded.

If transaction fails, the object remains tagged temporary/orphan and cleanup is enqueued.

## 10. Password delivery — locked decision

Default: **one-time authenticated portal reveal**.

1. User signs in to the former-employee realm.
2. User performs step-up authentication with TOTP/WebAuthn or fresh credential.
3. API verifies user/case/copy, session age under five minutes and no prior reveal.
4. Password is displayed once for 60 seconds; it is never sent in the same email as the link.
5. Reveal is audited and secret is marked revealed.
6. If lost, the copy is revoked and a new copy/password is generated.

Fallback: verified SMS only when portal reveal is unavailable, the registered number was verified
before separation, the organisation policy allows it and an exception is audited. Email password
delivery is prohibited.

## 11. Download

Issue a single-use, five-minute signed URL or stream through an authorised endpoint. Audit successful
and denied attempts. Protected copies expire after 90 days; the released master remains.
