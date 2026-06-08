FROM python:3.12-slim AS build
ENV PIP_DISABLE_PIP_VERSION_CHECK=1
WORKDIR /build
COPY apps/api/pyproject.toml ./
COPY apps/api/app ./app
RUN python -m venv /venv  && /venv/bin/pip install --no-cache-dir .

FROM python:3.12-slim AS runtime
ENV PATH=/venv/bin:$PATH     PYTHONDONTWRITEBYTECODE=1     PYTHONUNBUFFERED=1
WORKDIR /app
RUN useradd --system --uid 10001 closureos
COPY --from=build /venv /venv
COPY --from=build /build/app ./app
USER closureos
EXPOSE 8000
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000", "--proxy-headers"]
