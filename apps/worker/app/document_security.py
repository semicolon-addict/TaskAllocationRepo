import secrets
from dataclasses import dataclass
from datetime import datetime


def generate_pdf_password() -> str:
    # 24 random bytes = 192 bits of source entropy before URL-safe encoding.
    return secrets.token_urlsafe(24)


@dataclass(frozen=True)
class WatermarkContext:
    classification: str
    recipient_display_name: str
    case_number: str
    copy_id: str
    downloaded_at: datetime

    def diagonal_lines(self) -> tuple[str, str]:
        return (
            f"{self.classification.upper()} • Issued to {self.recipient_display_name}",
            f"Case {self.case_number} • Copy {self.copy_id}",
        )

    def footer(self, page: int, pages: int) -> str:
        return (
            f"Copy {self.copy_id} • {self.downloaded_at.isoformat()} • "
            f"Page {page}/{pages} • Unauthorised redistribution prohibited"
        )
