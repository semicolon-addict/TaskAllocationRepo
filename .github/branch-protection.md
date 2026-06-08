# Branch Protection

Protect `main` with:

- pull request required;
- at least one approval, two for security/authorization/database/document-release code;
- dismiss stale approvals after new commits;
- Code Owner review for critical paths;
- required checks: Blueprint Quality, Backend CI, Frontend CI, Security Checks, Container Build;
- branch must be up to date before merge;
- no force push or deletion;
- signed commits or verified signatures where organisation policy supports them;
- administrators are not exempt from required checks;
- production deployment requires protected environment approval.

Staging E2E is required before production promotion, even though it is not required for every
documentation-only PR.
