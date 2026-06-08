# Test Scaffold

## Unit commands

```powershell
cd apps/api
uv run pytest ../../tests/unit/api --cov=app --cov-fail-under=80

cd ../worker
uv run pytest ../../tests/unit/worker --cov=app --cov-fail-under=80

cd ../..
$env:PYTHONPATH="packages/contracts/python"
python -m pytest tests/unit/contracts
```

## Integration

Set `CLOSUREOS_TEST_DATABASE_URL` to a disposable PostgreSQL database. Tests apply every SQL migration
file, seed two tenants, then prove tenant and former-employee isolation.

## Data policy

All fixtures are synthetic and deterministic. Provider fixtures must be redacted and may not contain
real phone, address, document or credential data.
