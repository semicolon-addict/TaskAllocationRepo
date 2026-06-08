# Core Data Flows

## Case creation

Authorised HR input → tenant/object validation → immutable employee snapshot → workflow version
selection → case/tasks/audit/outbox commit together → post-commit notification.

## Approval

Scoped request → state/version check → append decision → update task/dependencies → audit/outbox in
same transaction → worker notifications/integration.

## Secure document access

Released document request → relationship and field policy → reauthentication when required →
personalised protected copy → short-lived controlled access → copy/download audit.

## Courier event

Validate endpoint controls → persist raw event/hash quickly → asynchronous normalization/deduplication
→ canonical append event → valid state advancement → employee-visible update and reconciliation.
