# RLS Principal-Class Matrix

`USING` controls existing-row visibility; `WITH CHECK` controls inserted/updated rows. Missing access
is deny-by-default. Configuration and platform tables also have restrictive former-employee denial
guards in `025_explicit_role_denials.sql`.

| Table group | Internal staff | Former employee | Service account |
|---|---|---|---|
| Organisation, departments, locations | own tenant; writes require role/policy | own tenant read | own tenant read |
| Employees/employment | permission and scope | own employee only | explicit employee scope |
| Employment snapshots | readable case | own case snapshot | scoped case read |
| Separation cases | permission/participant/grant | own case | explicit service permission |
| Workflow definitions/stages/tasks | manage/read | denied | read/configured service |
| Runtime task/approval | readable case and approver policy | own employee-visible branch | scoped workflow service |
| Compliance requirements | manage/read | denied | read |
| Case requirements/evidence/exceptions | readable/editable case | own employee-visible rows | scoped case service |
| Documents/versions | case + document permission | own released employee-visible documents | document service scope |
| Document access log | audit permission | own access events | insert/service audit |
| Delivery orders/events | readable case and delivery permission | own case tracking | delivery service scope |
| Notification outbox | operational read | denied | send/retry scope |
| Audit | audit permission or readable case | curated own-case events | insert/scoped processing |
| Identity grants | access managers or subject | own active grant metadata | scoped read |
| Delegations | delegator/delegate/access manager | denied | scoped read |
| Provider accounts/webhooks | delivery managers | denied | integration service |
| Settlement | finance/authorised case | employee-visible version only | payroll adapter |
| Legal holds | legal/audit permission | denied | retention/legal service |

The API never relies on RLS alone: action and field policy runs before SQL, while RLS provides a
second tenant/object isolation boundary.
