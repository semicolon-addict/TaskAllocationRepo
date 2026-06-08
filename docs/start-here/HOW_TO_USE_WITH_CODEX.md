# Working with Codex

Start at repository root and ask Codex to report the instruction files and skills it detected. Use
Plan mode for cross-module work. Explicitly invoke a project skill for high-risk work.

Examples:

```text
$product-specification turn this idea into testable acceptance criteria
$architecture-review-gate review this proposed boundary and data flow
$database-migration-review inspect locking, RLS and rollback risk
$access-control-review create a permission decision table
$document-security-review review release and protected-download flow
$courier-integration-review review webhook and reconciliation behaviour
$release-readiness issue a Go, Conditional Go or No-Go decision
```

Completion reports must list files, decisions, migrations, tests, commands, unresolved risks and
rollback implications.
