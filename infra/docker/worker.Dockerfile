FROM python:3.12-slim AS build
ENV PIP_DISABLE_PIP_VERSION_CHECK=1
WORKDIR /build
COPY apps/worker/pyproject.toml ./
COPY apps/worker/app ./app
RUN python -m venv /venv  && /venv/bin/pip install --no-cache-dir .

FROM python:3.12-slim AS runtime
ENV PATH=/venv/bin:$PATH     PYTHONDONTWRITEBYTECODE=1     PYTHONUNBUFFERED=1
WORKDIR /app
RUN useradd --system --uid 10001 closureos
COPY --from=build /venv /venv
COPY --from=build /build/app ./app
USER closureos
CMD ["python", "-m", "app.main"]
