# Deployment Pipeline

1. PR checks run format, lint, type, unit, PostgreSQL integration, migration, secret, dependency and
   container build checks.
2. Merge creates immutable images tagged by commit SHA and records digests.
3. Staging deployment is manually approved and uses GitHub OIDC into AWS.
4. Run expand-compatible migration task before application rollout.
5. Deploy API/worker/web with health/readiness gates.
6. Run staging E2E case-creation and selected document/courier smoke tests.
7. Production promotion references the exact staging-tested image digests.
8. Contract migrations and destructive cleanup occur only after compatibility window and separate
   approval.
9. Rollback uses previous image digests; database changes follow forward-recovery plan when downgrade
   is unsafe.
