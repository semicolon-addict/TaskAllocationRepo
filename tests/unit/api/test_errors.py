from app.core.errors import ProblemDetail


def test_problem_detail_serializes_stable_error_contract() -> None:
    problem = ProblemDetail(
        type="https://errors.example/conflict",
        title="Conflict",
        status=409,
        code="VERSION_CONFLICT",
        detail="Refresh and retry.",
        request_id="request-1",
        field_errors=[],
    )
    assert problem.as_dict()["code"] == "VERSION_CONFLICT"
    assert problem.as_dict()["status"] == 409
