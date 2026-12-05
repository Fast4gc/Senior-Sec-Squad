#!/usr/bin/env bash
# Mantem a copia distribuivel sincronizada com os arquivos canonicos do projeto.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

cp "$ROOT/.claude/skills/senior-sec-squad/SKILL.md" "$ROOT/skills/senior-sec-squad/SKILL.md"
cp "$ROOT/.claude/skills/senior-sec-squad/README.md" "$ROOT/skills/senior-sec-squad/README.md"
cp "$ROOT/.agents/senior-sec-squad/"*.md "$ROOT/skills/senior-sec-squad/agents/"

echo "skills/senior-sec-squad/ sincronizado"
