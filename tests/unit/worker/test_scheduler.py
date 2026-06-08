from datetime import UTC, datetime

from app.scheduler import schedule_window_key


def test_schedule_window_key_is_stable_for_same_window() -> None:
    a = schedule_window_key("evaluate-due", datetime(2026, 6, 5, 12, 7, tzinfo=UTC))
    b = schedule_window_key("evaluate-due", datetime(2026, 6, 5, 12, 9, tzinfo=UTC))
    assert a == b
    assert "12:05:00" in a
