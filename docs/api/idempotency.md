# Idempotency

Required for external case creation, approval, document generation/release/copy, shipment create/
cancel, settlement import and closure. Scope key to organisation, actor/integration and command.
Persist request hash, response summary and expiry. Same key with different request is conflict.
