# Payroll Settlement Integration

ClosureOS does not calculate full-and-final settlement. Payroll remains the authoritative calculator.

## Primary flow: signed import API

1. ClosureOS creates a settlement request with case ID, employee payroll reference and expected source
   version.
2. Payroll calculates and POSTs a versioned payload to `/api/v1/integrations/payroll/settlements`.
3. The request uses mTLS or OAuth2 client credentials, `Idempotency-Key`, source batch ID, calculation
   version and detached payload signature.
4. ClosureOS validates organisation, employee, currency, decimal precision, totals, source version and
   signature.
5. An immutable settlement-import record is stored.
6. Finance reviews and decides which approved fields are employee-visible.
7. Corrections arrive as a new source version that supersedes the prior import; nothing is overwritten.

## Fallback: encrypted SFTP CSV

- One PGP-encrypted file per batch.
- Filename and manifest include organisation, batch ID and schema version.
- SHA-256 manifest and detached signature.
- Landing quarantine, schema validation and duplicate detection.
- Invalid rows do not partially update cases.
- Reconciliation report returns accepted/rejected counts to payroll.

## Manual emergency import

Only Finance Supervisor + HR Approver can use it. It requires source evidence, reason, dual approval
and is marked `MANUAL_OVERRIDE`. It never presents itself as a payroll-originated record.

## Minimum payload

Case ID, employee/payroll reference, source batch/version, currency, gross payable, recoveries,
reimbursements, tax/withholding, net payable, calculation date, payment status, payment reference and
employee-visible line items.
