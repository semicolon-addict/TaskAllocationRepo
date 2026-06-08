# Runbook: Failed Document Generation

## Trigger

- `generate_document` or `encrypt_pdf` dead-lettered;
- document remains GENERATING/VALIDATING beyond 10 minutes;
- checksum, font, qpdf or object-storage validation fails.

## Immediate actions

1. Identify organisation, case, document version, job and correlation ID.
2. Confirm no failed draft is employee-visible.
3. If a protected copy or temporary object exists, block signed URLs and tag it `quarantine=true`.
4. Preserve job attempts, sanitized renderer logs, template hash and input hash.
5. Do not change the document to Released manually.

## Diagnosis

Check in order:

1. Source fields satisfy the template schema.
2. Template object version and SHA-256 match the published version.
3. Assets/fonts exist and no remote URL is referenced.
4. WeasyPrint resource and timeout limits.
5. Raw PDF page count/media box/font validation.
6. Signature provider envelope, if applicable.
7. Watermark context and copy ID.
8. qpdf exit status and wrong/empty-password verification.
9. S3/KMS permissions and object metadata.
10. Database transaction or row-version conflict.

## Recovery

- Invalid source/template: correct through a new template or source-data version, then create a new
  document version.
- Transient renderer/storage failure: retry the same job/idempotency key.
- Object uploaded but DB commit failed: reconciliation attaches it only when object metadata,
  generation input hash, copy ID and SHA-256 exactly match. Otherwise enqueue orphan cleanup.
- Password secret created but copy failed: revoke secret, remove/quarantine object and regenerate a
  new copy/password.
- Signed artifact invalid: quarantine, cancel/recreate provider envelope and open a document exception.

## Validation

- prior released version unchanged;
- corrected version has expected template/input hashes;
- protected copy requires intended password and rejects wrong/empty password;
- watermark appears on every page;
- object uses private ACL and SSE-KMS;
- audit and access log are complete;
- employee receives only the corrected released version.

## Escalation

SEV-1 for incorrect release or cross-case watermark. SEV-2 when all document generation is blocked.
Notify Document Owner, Security and Legal for incorrect official documents.
