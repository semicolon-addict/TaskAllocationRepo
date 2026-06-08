import contextvars
import uuid
from dataclasses import dataclass

request_id_var: contextvars.ContextVar[str | None] = contextvars.ContextVar(
    "request_id", default=None
)
correlation_id_var: contextvars.ContextVar[str | None] = contextvars.ContextVar(
    "correlation_id", default=None
)


@dataclass(frozen=True)
class RequestContext:
    request_id: str
    correlation_id: str

    @classmethod
    def create(
        cls,
        request_id: str | None = None,
        correlation_id: str | None = None,
    ) -> "RequestContext":
        return cls(
            request_id=request_id or str(uuid.uuid4()),
            correlation_id=correlation_id or str(uuid.uuid4()),
        )

    def install(self) -> None:
        request_id_var.set(self.request_id)
        correlation_id_var.set(self.correlation_id)
