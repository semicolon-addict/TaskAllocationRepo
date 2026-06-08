# ADR: Use a modular monolith

**Status:** Accepted  
**Date:** 2026-06-05

## Decision
Use one repository/database with web, API, worker and scheduler processes.

## Rationale
Lower distributed failure and operational cost while preserving explicit modules.

## Consequences
Enforce boundaries and contracts; extract only under measured need.

## Revisit
Revisit only when measured scale, regulation, ownership or provider constraints invalidate the
assumptions.
