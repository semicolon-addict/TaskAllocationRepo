---
name: maintainability-quality-gate
description: "Use whenever Codex generates, expands or reviews ClosureOS code to prevent AI slop, placeholder-heavy output, duplicate abstractions, overengineering and unmaintainable changes."
---

# Maintainability Quality Gate

The goal is not maximum code volume. The goal is the smallest complete change that another engineer
can understand, test, operate and safely modify.

## Before coding

1. Read applicable instructions and existing patterns.
2. Search for an existing module, type, helper or contract before creating one.
3. State the invariant and user-visible outcome.
4. Choose the simplest design that satisfies current acceptance criteria.
5. Identify what will be deleted or replaced, not only what will be added.

## Reject AI slop

Do not produce:

- empty wrappers, generic “manager/service/helper” layers without a responsibility;
- duplicated DTOs, status enums or provider mappings;
- huge files combining routes, persistence, policy and integrations;
- speculative abstractions for unknown future requirements;
- placeholder production methods, fake data, `pass`, `NotImplementedError` or silent TODOs;
- comments that merely restate code;
- broad `except Exception` that hides failure;
- `any`, untyped dictionaries or dynamic field access where a stable contract exists;
- one-off hard-coded permissions, tenant IDs, colours, timeouts or retry counts;
- dead code, unused dependency or commented-out implementation;
- tests that assert only mocks were called or snapshots changed;
- misleading “production ready” claims.

## Required review

For every change:

- explain module ownership and why the new abstraction is needed;
- keep functions focused and names domain-specific;
- keep public types and errors explicit;
- centralise true shared constants, not unrelated convenience;
- handle failure, cancellation, timeout and authorization;
- add tests at the lowest reliable layer;
- remove obsolete code and imports;
- update docs and runbooks only where behaviour changed;
- run `python tools/anti-slop-check.py`;
- inspect the final diff for accidental duplication and excessive generated prose.

## Complexity limits

A limit is a review trigger, not an automatic refactor:

- function over 50 logical lines;
- class over 300 lines;
- module over 600 lines;
- cyclomatic complexity above 10;
- more than five positional parameters;
- three or more nearly identical branches;
- new dependency for a function achievable safely in fewer than about 30 clear lines.

When a limit is crossed, document the reason or simplify.

## Completion report

Include:

- code removed as well as added;
- existing patterns reused;
- new abstractions and their single responsibility;
- complexity or duplication concerns;
- tests proving behaviour;
- remaining intentional TODO linked to an issue.

No vague praise. Report concrete evidence.
