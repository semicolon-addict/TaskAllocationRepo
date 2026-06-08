from closureos_contracts.courier import CanonicalStatus


def test_canonical_status_contains_terminal_and_exception_states() -> None:
    assert CanonicalStatus.DELIVERED.value == "DELIVERED"
    assert CanonicalStatus.RETURNED_TO_ORIGIN.value == "RETURNED_TO_ORIGIN"
    assert CanonicalStatus.LOST.value == "LOST"
    assert CanonicalStatus.UNKNOWN.value == "UNKNOWN"
