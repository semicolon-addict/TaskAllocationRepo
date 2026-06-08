# Authentication and Authorization

## Identity contexts

1. Internal workforce through enterprise OIDC/SAML.
2. Former employees through a separate verified personal-contact realm.
3. Delivery partners through restricted assigned-shipment identities.
4. Services through short-lived machine credentials.

Avoid application-managed passwords where practical. Keycloak is suitable for local development.

## Decision

```text
allow = role permission
    AND organisation
    AND object relationship
    AND attribute constraints
    AND field visibility
    AND time/grant validity
    AND resource state
```

Enforcement uses API policy, PostgreSQL RLS, object-storage policy and UI hints. UI visibility is never
the security boundary.
