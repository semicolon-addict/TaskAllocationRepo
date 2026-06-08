# Acceptance Criteria Catalogue

- Case creation requires organisation, employee snapshot, type and last working date.
- Case number is unique per organisation and workflow version is fixed.
- Former employees cannot retrieve another case by guessing an ID.
- Technical administrators do not automatically read sensitive documents.
- Released document versions cannot be overwritten.
- Sensitive copies contain the intended watermark and require a random password.
- Passwords never appear in logs.
- Downloads record user, copy ID, version and time.
- Duplicate courier events create one canonical event.
- Out-of-order events cannot move Delivered back to In Transit.
- Invalid webhooks remain quarantined and visible.
