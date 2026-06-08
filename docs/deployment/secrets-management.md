# Secrets Management

## Storage

Production secrets live in AWS Secrets Manager or KMS-backed Parameter Store in `ap-south-1`.
GitHub uses OIDC to assume deployment roles; long-lived AWS access keys are prohibited.

## Categories

- Keycloak client credentials
- database credentials
- courier/signing/payroll provider secrets
- S3/KMS references
- PDF copy passwords
- webhook path/header secrets

## Rules

- no secret in GitHub variables, images, Terraform state without encryption, logs or test fixtures;
- environment-specific secret path and least-privilege IAM;
- rotation owner and expiry for every secret;
- application reads at startup or through a cached provider with bounded refresh;
- secret values never become metrics labels or exception text;
- staging and production use different provider accounts/keys;
- document-copy password secrets expire after 90 days.

Deployment workflows use protected GitHub Environments and OIDC. Human retrieval is break-glass and
audited.
