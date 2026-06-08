from app.core.request_context import RequestContext


def test_request_context_generates_stable_ids() -> None:
    context = RequestContext.create()
    assert context.request_id
    assert context.correlation_id
    assert context.request_id != context.correlation_id
