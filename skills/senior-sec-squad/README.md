# senior-sec-squad

A five-agent backend and AppSec team: threat research, static review, skeptical triage, `MapMental.md`, then fixes, cleanup, and assisted deploy.

Works with Claude Code, Codex CLI, OpenCode, and Cursor.

## Covers

- Assistant-written code: secrets, JWT/auth, SQL and NoSQL injection, SSRF, IDOR, CORS, permissions
- Source-to-sink review with OWASP ASVS, CWE Top 25, and STRIDE
- False-positive triage that argues against every finding
- Context compression into `MapMental.md` with four fixed tags
- Surgical fixes with regression tests and API contracts preserved
- Dead-code and duplicate-function cleanup
- Deploy commands printed and paused for your approval

## Use it

Run `/senior-sec-squad` in Claude Code, or paste this into any tool:

> Execute the `senior-sec-squad` flow in this repo, following `AGENTS.md` and `.claude/skills/senior-sec-squad/SKILL.md`. Stop before any remote command.

Full docs, architecture, handoff contracts, and FAQ live in the root `README.md`. Portuguese version: `README.pt-BR.md`.
