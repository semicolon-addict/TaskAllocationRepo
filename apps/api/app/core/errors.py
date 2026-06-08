from dataclasses import dataclass
from typing import Any


@dataclass(frozen=True)
class ProblemDetail:
    type: str
    title: str
    status: int
    code: str
    detail: str
    request_id: str
    field_errors: list[dict[str, Any]]

    def as_dict(self) -> dict[str, Any]:
        return {
            "type": self.type,
            "title": self.title,
            "status": self.status,
            "code": self.code,
            "detail": self.detail,
            "request_id": self.request_id,
            "field_errors": self.field_errors,
        }
