# Retention and Legal Hold Policy

This is the initial product default, not legal advice. Organisation legal counsel may configure a
stricter table after review.

## Default periods from case closure

- Case, status history, approvals, exceptions, compliance evidence and released document masters:
  **7 years**
- Audit events tied to a case or document: **7 years**
- Settlement import records and payment references: **7 years**
- Delivery orders, shipment events and proof of delivery: **3 years**
- Raw sanitized courier webhook payloads: **2 years**
- Notification delivery metadata: **1 year**
- Personalized protected PDF copies: **90 days**, then object and password secret are deleted
- Temporary/orphan render artifacts: **24 hours**
- Authentication event detail: **1 year**, subject to security policy

## Legal hold

A legal hold contains scope, reason, legal owner, start, review date and release approval. It blocks
retention deletion for all matching cases, documents, evidence, audit, settlement and delivery data.
A hold can be created/released only by Legal/Compliance permission, and both actions are audited.

## Deletion approval

1. Retention job produces a dry-run manifest with counts, case IDs, object versions and hashes.
2. HR Records Owner confirms business eligibility.
3. Data Protection Officer and Legal Records Owner provide dual approval.
4. Job rechecks legal holds and case status immediately before deletion.
5. Database records are anonymized/deleted according to policy, object versions are removed or
   crypto-erased, and a non-personal deletion certificate is retained.
6. Any mismatch stops the batch; partial deletion is reconciled before retry.

No normal administrator can bypass a legal hold.
