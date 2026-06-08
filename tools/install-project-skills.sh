#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CODEX_HOME="${CODEX_HOME:-$HOME/.codex}"
DEST="$CODEX_HOME/skills"
mkdir -p "$DEST"
cp -R "$ROOT/.agents/skills/." "$DEST/"
echo "Installed ClosureOS skills into $DEST"
echo "Restart Codex if the skill list does not refresh."
