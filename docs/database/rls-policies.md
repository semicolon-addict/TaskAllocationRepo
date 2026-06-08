# Row-Level Security Implementation

Concrete expressions are in `docs/database/sql/020_security_functions_and_rls.sql`.

## Session context

The API sets these transaction-local values only after verifying the access token:

```sql
SELECT set_config('app.organisation_id', :organisation_id, true);
SELECT set_config('app.user_id', :user_id, true);
SELECT set_config('app.principal_type', :principal_type, true);
SELECT set_config('app.employee_id', COALESCE(:employee_id, ''), true);
```

Never accept organisation or user context directly from an HTTP header controlled by the caller.

## Helper functions

- `current_organisation_id`
- `current_user_id`
- `current_principal_type`
- `current_employee_id`
- `has_permission`
- `can_read_case`
- `can_edit_case`
- `can_read_document`

The helper functions are `SECURITY DEFINER` with fixed `search_path` and must be owned by a role the
runtime cannot assume.

## Runtime roles

- `closureos_owner`: schema owner; no login in production.
- `closureos_migration`: migration job only.
- `closureos_app`: API runtime, subject to forced RLS.
- `closureos_worker`: worker runtime, subject to forced RLS and explicit service context.
- `closureos_reporting`: read-only views, no base-table bypass.
- `closureos_break_glass`: disabled by default, time-bound approval and audit.

## Test requirements

Test every policy for read, insert, update and delete. Specifically verify missing context fails
closed, former employees see only employee-visible records and released versions, delivery partners
receive a dedicated projection rather than base HR rows, and runtime roles cannot bypass forced RLS.
