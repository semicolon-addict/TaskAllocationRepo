from closureos_contracts.domain import NotificationStatus


def test_notification_failure_is_not_hidden() -> None:
    values = {item.value for item in NotificationStatus}
    assert "FAILED" in values
    assert "DEAD_LETTER" in values
