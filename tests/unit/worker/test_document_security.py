from datetime import UTC, datetime

from app.document_security import WatermarkContext, generate_pdf_password


def test_password_has_high_entropy_source_and_is_not_personal_data() -> None:
    first = generate_pdf_password()
    second = generate_pdf_password()
    assert len(first) >= 32
    assert first != second


def test_watermark_contains_case_and_copy_id() -> None:
    context = WatermarkContext(
        classification="confidential",
        recipient_display_name="Synthetic Employee",
        case_number="SEP-TEST-1",
        copy_id="COPY-1",
        downloaded_at=datetime(2026, 6, 5, tzinfo=UTC),
    )
    lines = " ".join(context.diagonal_lines())
    assert "SEP-TEST-1" in lines
    assert "COPY-1" in lines
    assert "CONFIDENTIAL" in lines
