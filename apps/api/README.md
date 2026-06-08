# API Reference Foundation

This small reference is runnable after PostgreSQL and dependencies are available:

```powershell
cd apps/api
uv sync --extra dev
uv run uvicorn app.main:app --reload
```

It demonstrates settings, request/correlation IDs, health/readiness, SQLAlchemy setup, token-claim
parsing and transaction-local RLS context. Add business modules one vertical slice at a time.
