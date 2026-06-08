# Locked Foundation Decisions

These decisions replace the earlier open-decision list for the initial implementation. A later change
requires an ADR.

| # | Decision | Locked choice |
|---|---|---|
| 1 | Product name | ClosureOS |
| 2 | Launch tenancy | One organisation at launch; tenant-safe schema and RLS from day one |
| 3 | Hosting | AWS Mumbai `ap-south-1`; ECS Fargate, RDS PostgreSQL Multi-AZ, S3, ElastiCache, KMS, Secrets Manager and WAF |
| 4 | Internal identity | Keycloak `closureos-internal`, brokering the organisation's enterprise OIDC/SAML provider |
| 5 | Former employee identity | Separate Keycloak `closureos-former` realm using verified personal email, temporary invitation and MFA for sensitive actions |
| 6 | Service identity | Separate Keycloak `closureos-service` realm; one confidential service-account client per workload/environment |
| 7 | Courier | Shiprocket sandbox first; Delhivery adapter second; manual courier adapter always available |
| 8 | Signing | Leegality as primary India-focused signing provider behind `SignatureAdapter`; controlled manual-signing fallback |
| 9 | PDF password | One-time authenticated portal reveal after step-up reauthentication; verified SMS fallback only under approved exception |
| 10 | Retention | Seven-year default for case/audit/released documents; legal hold overrides; dual approval for deletion |
| 11 | Settlement source | Payroll remains source of truth; signed versioned settlement import API with encrypted SFTP CSV fallback |
| 12 | Mobile | Responsive web for MVP; no native app |
| 13 | Workflow editing | Versioned constrained templates; no arbitrary code or open scripting |
| 14 | AI | No autonomous decision or release in MVP |

## Procurement caveat

Courier and signing provider choices are implementation defaults. Production activation requires
commercial, privacy, security, data-residency and legal review. The adapter contract prevents vendor
lock-in and preserves a manual fallback.
