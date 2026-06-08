# Courier Integration Architecture

Domain modules call a stable gateway:

`check_serviceability`, `quote`, `create_shipment`, `schedule_pickup`, `get_label`,
`cancel_shipment`, `track`, `fetch_proof_of_delivery`, `verify_and_accept_webhook`.

First adapter: Shiprocket sandbox, subject to commercial/API validation. Design a Delhivery-ready
second adapter and manual fallback.

Provider payloads contain only recipient, verified contact, address, package measurements and neutral
description. They exclude separation reason, settlement, HR comments and document contents.

Persist webhooks before processing; deduplicate; preserve sanitized payload; map canonical status;
reject invalid backward transitions; reconcile periodically; retry with bounds; allow reasoned manual
resolution.
