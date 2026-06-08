import pytest

from closureos_contracts.domain import TASK_TRANSITIONS, TaskStatus, assert_transition


def test_submitted_task_requires_decision_path() -> None:
    assert_transition(TaskStatus.SUBMITTED, TaskStatus.APPROVED, TASK_TRANSITIONS)
    with pytest.raises(ValueError):
        assert_transition(TaskStatus.SUBMITTED, TaskStatus.NOT_STARTED, TASK_TRANSITIONS)
