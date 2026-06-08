# ADR: Use PostgreSQL as system of record

**Status:** Accepted  
**Date:** 2026-06-05

## Decision
Use relational data, constraints, transactions, RLS and append-oriented events.

## Rationale
The domain is highly relational and integrity/concurrency/reporting heavy.

## Consequences
Files remain in object storage and JSONB remains limited.

## Revisit
Revisit only when measured scale, regulation, ownership or provider constraints invalidate the
assumptions.
