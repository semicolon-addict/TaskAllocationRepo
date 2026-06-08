import pytest

from closureos_contracts.domain import CASE_TRANSITIONS, CaseStatus, assert_transition


def test_case_can_close_only_from_ready_state() -> None:
    assert_transition(CaseStatus.READY_FOR_CLOSURE, CaseStatus.CLOSED, CASE_TRANSITIONS)
    with pytest.raises(ValueError):
        assert_transition(CaseStatus.IN_CLEARANCE, CaseStatus.CLOSED, CASE_TRANSITIONS)
