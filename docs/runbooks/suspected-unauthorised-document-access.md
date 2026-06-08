# Runbook: Suspected Unauthorised Document Access

## Severity

Treat as SEV-1 until scope is known.

## Containment

1. Revoke active signed URLs and affected document-copy secrets.
2. Revoke user/service sessions and set identity not-before.
3. Disable the affected identity/client if compromise is plausible.
4. Preserve audit, access logs, identity events, WAF logs, object access logs and copy metadata.
5. Do not delete evidence or regenerate files until Security approves.

## Investigation

- document, version, copy ID, recipient and classification;
- allowed/denied access events and request/correlation IDs;
- token issuer, subject, audience, org claim and local identity mapping;
- RLS policy and runtime role;
- signed URL issue/use time and IP/user-agent hashes;
- whether the PDF watermark identifies recipient/copy;
- whether access crossed tenant, case or grace-period boundaries.

## Recovery

1. Correct policy, identity mapping or credential issue.
2. Rotate affected service/webhook credentials.
3. Revoke compromised copies and issue new copies only after approval.
4. Verify negative access tests and RLS in staging.
5. Notify affected owners and follow legal/regulatory assessment.
6. Deploy with heightened monitoring and review all similar access paths.

## Closure evidence

Complete timeline, affected records, containment time, root cause, policy/test changes, notification
decision, and proof that access is no longer possible.
