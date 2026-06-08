# Audit Schema

Fields: ID, organisation, case, actor type/ID/role snapshot, action, resource, previous/new summaries,
reason, source, request/correlation IDs, occurred/recorded times and policy-approved redacted context.

Record case/workflow, assignment, approval, waiver, exception, finance status, permission, sensitive
view/download, document generation/release/revoke, address change, shipment, export and closure.

Application roles insert but do not update/delete audit rows. Archive through controlled append-only
jobs. Hash chaining is optional for regulatory need, not a substitute for access control.
