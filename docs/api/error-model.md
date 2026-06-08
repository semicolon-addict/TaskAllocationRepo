# Error Model

```json
{
  "type": "https://errors.closureos.example/conflict",
  "title": "Case state changed",
  "status": 409,
  "code": "CASE_VERSION_CONFLICT",
  "detail": "Refresh the case before retrying.",
  "request_id": "uuid",
  "field_errors": []
}
```

Do not expose stack, SQL, tokens or restricted reasons. Denial should not confirm an inaccessible
object exists.
