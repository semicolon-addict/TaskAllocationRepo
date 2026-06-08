from closureos_contracts.domain import ApprovalDecision


def test_approval_decision_values_are_explicit() -> None:
    assert {item.value for item in ApprovalDecision} == {
        "APPROVED", "REJECTED", "RETURNED", "ABSTAINED", "CANCELLED"
    }
