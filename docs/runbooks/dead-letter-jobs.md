# Runbook: Dead-Letter Job

## Trigger

A durable job reaches `DEAD_LETTER`, a critical job exhausts retries, or an operator quarantines a job
because replay may be unsafe.

## Triage

1. Capture job ID, job type, organisation, aggregate, idempotency key, attempt history and final
   failure class.
2. Determine whether an external side effect may already exist.
3. Check related audit, outbox, provider request IDs and aggregate row version.
4. Do not edit the original payload, reset its attempts or delete the row.
5. Classify severity:
   - SEV-1 for security, cross-tenant, incorrect release or lost sensitive delivery;
   - SEV-2 for provider-wide or closure-blocking failures;
   - SEV-3 for isolated recoverable work.

## Reconciliation before replay

- Courier: query by merchant reference/AWB.
- Signing: query envelope by merchant reference/provider ID.
- Notification: query provider message ID when supported.
- Document: compare object metadata, copy ID, input hash and SHA-256.
- Case closure: reevaluate closure criteria and expected row version.
- Payroll: reconcile source batch/version and payload hash.

## Operator decision

- **Retry:** correct the cause and create a new job linked to the original.
- **Resolve:** no replay is needed; record why and prove aggregate/provider state.
- **Cancel:** authorised business owner cancels the intended action.
- **Incident:** escalate under the on-call policy.

Every action records operator, time, reason, evidence and the replacement job ID where applicable.

## Validation and closure

Verify final aggregate state, audit history, provider state, employee-visible status and absence of
duplicate side effects. Confirm queue age and dead-letter alerts return to normal. Create a corrective
action when failure resulted from missing validation, unclear retry classification, provider contract
drift or inadequate monitoring.
