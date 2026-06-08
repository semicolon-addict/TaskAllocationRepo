# Disaster Recovery

Initial targets: RPO 5–15 minutes and RTO 60–120 minutes, validated through drills.

Back up PostgreSQL with PITR, object versions, template/configuration export, secret recovery and
infrastructure definitions. Restore in isolation, align database and object versions, validate hashes,
disable external side effects, reconcile outbox/providers, run integrity queries and resume only after
approval. Test quarterly and after major architecture changes.
