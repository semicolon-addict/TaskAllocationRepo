# Resilience Test Rules

Kill workers after commit, replay webhooks, reverse event order, expire leases, simulate storage and
courier downtime, then verify recovery/reconciliation. No committed business state may disappear.
