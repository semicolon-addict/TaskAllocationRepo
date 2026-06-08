from collections.abc import Awaitable, Callable

from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse
from starlette.responses import Response

from app.core.config import get_settings
from app.core.request_context import RequestContext
from app.db.session import build_engine
from app.routes import foundation_slice, health


def create_app() -> FastAPI:
    settings = get_settings()
    engine = build_engine(settings)
    app = FastAPI(
        title="ClosureOS API",
        version="0.1.0",
        docs_url="/docs" if settings.environment != "production" else None,
    )
    app.dependency_overrides[health.get_engine] = lambda: engine
    app.include_router(health.router)
    app.include_router(foundation_slice.router)

    @app.middleware("http")
    async def request_context_middleware(
        request: Request,
        call_next: Callable[[Request], Awaitable[Response]],
    ) -> Response:
        context = RequestContext.create(
            request_id=request.headers.get("x-request-id"),
            correlation_id=request.headers.get("x-correlation-id"),
        )
        context.install()
        response = await call_next(request)
        response.headers["x-request-id"] = context.request_id
        response.headers["x-correlation-id"] = context.correlation_id
        return response

    @app.exception_handler(Exception)
    async def unexpected_error_handler(request: Request, exc: Exception) -> JSONResponse:
        context = RequestContext.create(request.headers.get("x-request-id"))
        return JSONResponse(
            status_code=500,
            content={
                "type": "https://errors.closureos.example/internal",
                "title": "Unexpected error",
                "status": 500,
                "code": "INTERNAL_ERROR",
                "detail": "The request could not be completed.",
                "request_id": context.request_id,
                "field_errors": [],
            },
        )

    return app


app = create_app()
