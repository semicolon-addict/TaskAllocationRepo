# Compensation and Reconciliation Matrix

| Operation | Partial failure | Detection | Forward compensation |
|---|---|---|---|
| Document render | temp PDF uploaded, DB commit failed | orphan tag + object inventory | enqueue `clean_orphan_object`; never expose temp object |
| PDF protect | password secret created, qpdf/upload failed | job failure and secret age | revoke secret; delete/tag temp file; master unchanged |
| Document metadata commit | protected object exists, copy event absent | orphan reconciliation by copy metadata | attach only if hash/copy ID match approved request; otherwise delete |
| Courier create | provider accepted, local response lost | query provider by merchant reference | adopt remote shipment and append reconciliation event |
| Courier create | local shipment row exists, provider rejected | terminal provider response | mark shipment failed; delivery order returns READY or opens exception |
| Courier cancellation | local cancelled, remote still active | provider poll | restore local `CANCEL_PENDING`; retry cancellation; alert after SLA |
| Notification | business committed, message failed | outbox retry/DLQ | business state remains; retry or alternate approved channel |
| Close case | closure committed, notification failed | audit/outbox mismatch | do not reopen; retry notification |
| Close case | evaluation stale before commit | row-version conflict | discard and reevaluate closure gate |
| Webhook | event invalid/unverifiable | verification profile | quarantine; poll provider; do not advance from webhook alone |
| Settlement import | payroll sent, local commit failed | source batch ID reconciliation | replay same idempotency key; do not manually duplicate values |

Every compensation is itself an audited command with an idempotency key.
