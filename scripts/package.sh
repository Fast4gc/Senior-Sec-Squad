#!/usr/bin/env bash
# Gera dist/senior-sec-squad.skill (zip com SKILL.md na raiz).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="$ROOT/skills/senior-sec-squad"
OUT="$ROOT/dist"
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

command -v zip >/dev/null 2>&1 || { echo "zip e necessario" >&2; exit 1; }
[ -f "$SRC/SKILL.md" ] || { echo "skills/senior-sec-squad/SKILL.md nao encontrado" >&2; exit 1; }

cp "$SRC/SKILL.md" "$STAGE/"
cp "$SRC/README.md" "$STAGE/"
cp -R "$SRC/agents" "$STAGE/agents"

mkdir -p "$OUT"
rm -f "$OUT/senior-sec-squad.skill"
(cd "$STAGE" && zip -qr "$OUT/senior-sec-squad.skill" .)

echo "gerado: $OUT/senior-sec-squad.skill"
