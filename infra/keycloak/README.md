# Keycloak Configuration

The three realm JSON files are importable **templates** for the pinned Keycloak release. They contain
no production secret or enterprise IdP metadata. Before deployment:

1. validate import against the pinned Keycloak container;
2. inject confidential-client secrets from Secrets Manager;
3. configure enterprise IdP and claim mapping;
4. verify required API claims;
5. test logout, not-before revocation and former-employee closure;
6. export the effective realm configuration into the protected configuration repository.

Never manage users in the master realm for application access.
