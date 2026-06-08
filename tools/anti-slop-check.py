from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
SCOPES = [ROOT / "apps", ROOT / "packages", ROOT / "infra"]
TEXT_EXTENSIONS = {".py", ".ts", ".tsx", ".js", ".mjs", ".sql", ".yml", ".yaml"}
IGNORED_PARTS = {
    ".next",
    ".turbo",
    "build",
    "coverage",
    "dist",
    "node_modules",
    "out",
    "playwright-report",
    "__pycache__",
}

critical_patterns = {
    "swallowed broad exception": re.compile(r"except\s+Exception\s*:\s*(?:#.*\n\s*)?pass\b", re.M),
    "production NotImplementedError": re.compile(r"raise\s+NotImplementedError"),
    "debugger statement": re.compile(r"\bdebugger\s*;"),
    "hard-coded private key": re.compile(r"BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY"),
    "placeholder security path": re.compile(
        r"\b(?:TODO|FIXME)\b.*\b(?:production|security|auth|tenant|document)\b", re.I
    ),
}

failures: list[str] = []
warnings: list[str] = []

for scope in SCOPES:
    if not scope.exists():
        continue
    for path in scope.rglob("*"):
        if IGNORED_PARTS.intersection(path.relative_to(ROOT).parts):
            continue
        if not path.is_file() or path.suffix not in TEXT_EXTENSIONS:
            continue

        text = path.read_text(encoding="utf-8", errors="replace")
        rel = path.relative_to(ROOT)

        for name, pattern in critical_patterns.items():
            if pattern.search(text):
                failures.append(f"{rel}: {name}")

        if path.suffix in {".ts", ".tsx", ".js", ".mjs"}:
            if re.search(r"(?<![\w])any(?![\w])", text):
                warnings.append(f"{rel}: review TypeScript any")
            if re.search(r"\bconsole\.log\(", text):
                warnings.append(f"{rel}: review console logging")

        if path.suffix == ".py":
            for match in re.finditer(r"except\s+Exception(?:\s+as\s+\w+)?\s*:", text):
                context = text[max(0, match.start() - 140):match.start()]
                if "maintainability-approved: broad-exception-boundary" not in context:
                    warnings.append(f"{rel}: broad exception requires boundary justification")
                    break

        lines = text.count("\n") + 1
        if lines > 600:
            warnings.append(f"{rel}: module has {lines} lines (review trigger >600)")

if warnings:
    print("Maintainability warnings:")
    print("\n".join(f"- {item}" for item in warnings))
if failures:
    print("Maintainability gate failures:")
    print("\n".join(f"- {item}" for item in failures))
    sys.exit(1)

print("Maintainability quality gate passed.")
