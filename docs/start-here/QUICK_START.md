# Quick Start

## First session

1. Confirm final product name and launch tenancy.
2. Review `docs/product/mvp-and-roadmap.md`.
3. Approve ADRs 0001–0006.
4. Resolve `OPEN_DECISIONS.md`.
5. Create the actual Git repository from this blueprint.
6. Install local skills using `tools/install-project-skills.ps1` or `.sh`.
7. Ask Codex to inspect all instructions and produce a Phase 0 plan.
8. Do not scaffold broad application code before the first vertical slice is approved.

## Recommended first vertical slice

HR creates a voluntary-separation case → workflow instance is generated → former employee completes
one task → manager approves → HR sees immutable audit history.

It deliberately excludes finance calculation, protected PDFs and courier integration until the case,
identity and authorization model is proven.
