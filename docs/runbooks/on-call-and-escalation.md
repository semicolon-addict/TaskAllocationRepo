# On-Call and Escalation

## Severity

| Severity | Definition | Acknowledge | Update cadence | Target mitigation |
|---|---|---:|---:|---:|
| SEV-1 | Cross-tenant exposure, unauthorised document access, widespread outage, data loss or incorrect document release | 10 min | 30 min | 60 min |
| SEV-2 | Major workflow blocked, document/courier/identity outage affecting many cases, missed scheduler for >30 min | 20 min | 60 min | 4 h |
| SEV-3 | Degraded feature, isolated provider failures, growing retry backlog with workaround | 4 business h | daily | 2 business days |
| SEV-4 | Minor defect, cosmetic issue or documentation gap | 1 business day | as agreed | planned sprint |

Targets are operational objectives, not guarantees.

## Escalation path

1. Primary platform on-call
2. Incident commander for SEV-1/2
3. Domain owner:
   - Identity/Security
   - Database/Platform
   - Documents/Signing
   - Courier/Delivery
   - HR Product
4. Data Protection Officer and Legal for suspected personal-data exposure
5. Provider support using contracted severity channel
6. Executive/business continuity owner for prolonged SEV-1

Replace team placeholders in CODEOWNERS and the private contact directory before pilot.

## Incident roles

- Incident Commander: coordinates and decides priority.
- Operations Lead: containment and recovery.
- Communications Lead: stakeholder updates.
- Scribe: timeline, commands, evidence and decisions.
- Domain Expert: provider or workflow expertise.

The person making production changes cannot be the only approver for destructive recovery.

## Communication rules

Do not place personal data, tokens, addresses, document contents or provider secrets in incident chat.
Use case IDs, copy IDs, shipment IDs and redacted correlation IDs. Preserve a timestamped timeline.
