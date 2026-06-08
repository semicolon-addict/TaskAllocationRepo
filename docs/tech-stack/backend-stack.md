# Backend Decisions

FastAPI provides typed HTTP/OpenAPI; routes stay thin. SQLAlchemy owns explicit transactions and avoids
unbounded lazy loading. Alembic owns schema evolution. PostgreSQL outbox/jobs keep durability simple.
Object storage records key/version/hash/size/MIME/classification in PostgreSQL. Provider code stays
behind adapters and domain services consume canonical results.
