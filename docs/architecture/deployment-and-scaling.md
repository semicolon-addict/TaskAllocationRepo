# Deployment and Scaling

Initial production: managed load balancer, two web/API replicas when budget permits, workers,
scheduler with PostgreSQL leader lock, managed PostgreSQL/PITR, managed Redis, encrypted object
storage, secret manager/KMS and central telemetry.

Containers run non-root, use pinned base digests, health/readiness, separate migration job, graceful
shutdown and no embedded secrets.

Scale by measuring/indexing, stateless replicas, worker categories, measured cache, reporting
replicas, selective partitioning and finally service extraction when ownership or pressure justifies
it. Kubernetes is not required initially.
