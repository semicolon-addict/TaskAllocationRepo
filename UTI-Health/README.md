# UTI Health Monitoring & Awareness Platform

Full-stack UTI awareness, risk assessment, monitoring, alerting, recommendation, and trend dashboard application.

## Stack

- React, TypeScript, TailwindCSS, React Query, Recharts
- Spring Boot, Spring Security, JWT
- PostgreSQL, Redis
- Docker Compose with nginx reverse proxy

## Run

```bash
docker-compose up -d
```

Open the app at:

```text
http://localhost:8088
```

Default admin seed:

```text
admin@uti.local / Admin@12345
```

Override `ADMIN_EMAIL`, `ADMIN_PASSWORD`, and `JWT_SECRET` in `docker-compose.yml` before production use.
