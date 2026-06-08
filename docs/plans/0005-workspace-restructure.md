# Workspace Restructure Plan

## Goal and user-visible outcome

Make the repository easier to scan as a company-style monorepo without changing product behavior.
The root should show runnable workspaces first (`apps`, `packages`, `tests`, `infra`, `tools`) and
move blueprint/reference material under a coherent `docs` tree.

## Context and applicable documents

Applies `AGENTS.md`, `RULES.md`, `PLANS.md`, `docs/start-here/QUICK_START.md`,
`docs/start-here/PROJECT_MAP.md`, root package configuration, CI workflows and tests that reference
repository paths.

## Included scope

- Move numbered blueprint folders into named folders under `docs/`.
- Move `reference-images` into `docs/assets/reference-images`.
- Rename root `scripts` to `tools`.
- Rename `infrastructure` to `infra`.
- Update references in docs, tests, validation scripts, seed scripts, Docker Compose and CI.
- Refresh `README.md` and the project map to describe the new layout.

## Excluded scope

- No domain, database, authorization or UI behavior changes.
- No dependency changes.
- No migration changes beyond file location references.
- No removal of generated build/cache folders unless already ignored by tooling.

## Assumptions and owner questions

The desired outcome is readability and conventional workspace navigation, not a package split or
service extraction. Existing application names remain unchanged.

## Proposed architecture and sequence

1. Create `docs` subfolders for product, planning, architecture, database, design-system, tech-stack,
   standards, testing, api, workflows, start-here and assets.
2. Move existing documentation and reference assets into those folders.
3. Move root operational scripts to `tools`.
4. Move deployment and identity infrastructure to `infra`.
5. Update path references and validation helpers.
6. Run targeted validation for file references, unit tests and source archive expectations.

## Data changes, migration, retention and rollback

There are no runtime data changes. Rollback is a file move reversal using the path mapping in this
plan and git diff.

## Failure modes, idempotency and recovery

Main risk is stale path references. Mitigation is global path search and targeted tests for contract,
integration and security files that read repository paths directly.

## Security, privacy and authorization

No authorization or sensitive data handling changes. Secret-management docs move with deployment
docs, and `.env.example` stays at the root.

## Logs, metrics, traces and alerts

No runtime observability changes.

## Milestones

1. Document target structure.
2. Move folders.
3. Update references.
4. Verify no stale old root paths remain.
5. Run focused tests and validation scripts.

## Tests and evidence

Run `python tools/validate-blueprint.py`, `python tools/anti-slop-check.py`, path-reference search,
and targeted Python tests that read moved files.

## Rollout and rollback

This is a source-tree-only change. Rollout is direct commit after validation. Rollback is to move the
folders back and restore the edited references.

## Definition of done

The root directory is readable, all moved-path references are updated, validation scripts pass or
skips are reported, and the project remains launchable with the same app/package names.
