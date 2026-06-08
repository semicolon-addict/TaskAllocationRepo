# ADR: Use encrypted object storage

**Status:** Accepted  
**Date:** 2026-06-05

## Decision
Store uploads, evidence, PDFs and proof outside PostgreSQL.

## Rationale
Lifecycle, versioning and delivery are better suited to object storage.

## Consequences
Database retains authoritative metadata, hash, class and version.

## Revisit
Revisit only when measured scale, regulation, ownership or provider constraints invalidate the
assumptions.
