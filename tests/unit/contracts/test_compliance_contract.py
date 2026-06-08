from closureos_contracts.domain import ExceptionStatus


def test_exception_has_remediation_and_terminal_states() -> None:
    values = {item.value for item in ExceptionStatus}
    assert "IN_REMEDIATION" in values
    assert {"RESOLVED", "WAIVED", "CANCELLED"}.issubset(values)
