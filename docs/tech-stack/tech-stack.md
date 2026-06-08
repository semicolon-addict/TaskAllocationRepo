# Approved Technology Stack

Frontend: Next.js 16 App Router, React 19, strict TypeScript, Tailwind, shadcn/Radix, Motion,
TanStack Query/Table, React Hook Form, Zod, Storybook, Vitest/Testing Library/Playwright, Recharts and
Lucide.

Backend: Python 3.12 baseline, FastAPI, Pydantic 2, SQLAlchemy 2, Alembic, PostgreSQL supported 17+,
Redis for transient use, PostgreSQL outbox/jobs, OpenTelemetry and S3-compatible storage.

Documents: controlled HTML/CSS, WeasyPrint, qpdf-compatible AES-256 tooling, SHA-256 and optional
approved e-signature adapter.

Infrastructure: Docker/Compose locally, managed containers in production, GitHub Actions, secret
manager/KMS, managed PostgreSQL/object storage and Prometheus/Grafana-compatible telemetry.

Pin exact patches after compatibility and security spike.
