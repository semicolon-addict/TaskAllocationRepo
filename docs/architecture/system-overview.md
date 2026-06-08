# System Overview

ClosureOS begins as a modular monolith with separately deployed web, API, worker and scheduler
processes. They share a repository and PostgreSQL but communicate through explicit module contracts
and durable events.

```mermaid
flowchart LR
  Former[Former Employee] --> Web[Next.js Web]
  Staff[Internal Staff] --> Web
  Partner[Delivery Partner] --> Web
  Web --> API[FastAPI]
  API --> DB[(PostgreSQL)]
  API --> Store[(Object Storage)]
  API --> Redis[(Redis)]
  API --> Outbox[(Outbox and Jobs)]
  Worker[Worker] --> Outbox
  Worker --> Store
  Worker --> Courier[Courier Providers]
  Worker --> Notify[Email and SMS]
  Scheduler[Scheduler] --> Outbox
  Courier --> Hook[Webhook Inbox]
  Hook --> API
```

Web owns presentation. API owns policy, transactions and contracts. Workers own PDFs, notifications,
provider calls and reconciliation. Scheduler uses a PostgreSQL leader lock. PostgreSQL owns durable
state. Object storage owns binaries. Redis is cache/rate-limit/transient coordination only.
