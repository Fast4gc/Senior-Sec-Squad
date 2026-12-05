# Senior Sec Squad

A five-agent backend and AppSec team for code review. It researches what is breaking in your stack, audits the source, drops the findings that do not hold up, and fixes the ones that do. Remote commands wait for your approval in the chat.

Works with Claude Code, Codex CLI, OpenCode, and Cursor. Also available in [Portuguese](README.pt-BR.md).

## Why this exists

Assistant-written code tends to fail in boring, repeatable ways: a token in a log line, a query built with string interpolation, an ID any user can change. The same mistakes show up project after project, and they are cheap to catch once you know where to look.

The review itself is where most setups get expensive. Five agents reading the whole repository five times will burn your context window before anyone writes a fix. So each agent here gets one short input and one short output. The fixer never sees the raw audit. It sees a small map of confirmed problems with the exact line and the exact change.

Two rules do not bend. Nothing in the pipeline produces an exploit or an attack payload. Nothing runs against a remote host until you approve the command.

## What it covers

**Threat research.** Recent CVEs, GitHub advisories, framework security docs, and the failure modes that keep showing up in AI-written code: hardcoded secrets, broken JWT handling, SQL and NoSQL injection, command and template injection, SSRF, IDOR, permissive CORS, missing CSRF protection, wide IAM roles, unpinned dependencies, missing rate limits and timeouts.

**Static review.** Data flow from source to sink, with the sanitizer in between. Auth and tenant checks on every route, middleware order, debug endpoints left in production, secrets in logs, unsafe storage and container defaults. The method comes from the Cloudflare `security-audit` and UnitOneAI `SecuritySkills` skills, with OWASP ASVS, the CWE Top 25, and STRIDE as a fallback when those are not installed.

**False positives.** Every finding gets argued against before it gets believed. The verifier checks for validation, global middleware, server-controlled values, dev-only code, safe sinks, and authorization handled elsewhere. Anything it cannot rule out is marked uncertain and stops there.

**Context compression.** Confirmed findings land in `MapMental.md` with four tags per item: severity, file and line, evidence, and the exact fix. The fix says what changes, what stays compatible, and which test proves it.

**Fix and cleanup.** Surgical edits with a regression test each. The local suite goes green before any refactoring, then dead code and duplicated functions come out. Remote deploy commands are printed for you to run.

## How a run goes

```
    AGENTS.md (short index)  +  SKILL.md (orchestrator)
                         |
              one HANDOFF artifact at a time
                         |
   +---------+----------+----------+----------+
   |         |          |          |          |
  1 Scout   2 Auditor  3 Verifier  4 Mapper  5 Fixer
     |         |          |          |          |
  risk-     findings-  findings-   MapMental  code, tests,
  checklist raw        confirmed   .md        pending commands
```

Steps 2 and 3 are the only ones that open source files, and they do it through targeted grep against patterns from the checklist. Step 5 reads `MapMental.md` and nothing else. When context gets large, run your tool's `/compact` before loading the next agent file.

The pipeline can end early. No suspects after step 2, or no confirmed findings after step 3, and you get a `MapMental.md` saying so with no code changes.

## Files

| File | Role |
|---|---|
| `AGENTS.md` | Short master index, read natively by Codex, OpenCode, and Cursor |
| `SQUAD-GUIDE.md` | Invocation guide for each tool |
| `.claude/skills/senior-sec-squad/SKILL.md` | Claude Code entrypoint and canonical orchestrator |
| `.agents/senior-sec-squad/01-threat-intel-scout.md` | Agent 1, threat research |
| `.agents/senior-sec-squad/02-security-auditor.md` | Agent 2, static review |
| `.agents/senior-sec-squad/03-skeptic-verifier.md` | Agent 3, skeptical triage |
| `.agents/senior-sec-squad/04-architect-mapper.md` | Agent 4, compression into `MapMental.md` |
| `.agents/senior-sec-squad/05-senior-fixer.md` | Agent 5, fixes, cleanup, assisted deploy |
| `.agents/senior-sec-squad/artifacts/` | Handoff artifacts, created at runtime |
| `MapMental.md` | Step 4 output at the repo root, created at runtime |

## Running it

Paste this into any of the four tools:

> Execute the `senior-sec-squad` flow in this repo, following `AGENTS.md` and `.claude/skills/senior-sec-squad/SKILL.md`. Full mode. Stop before any remote command.

| Mode | Steps | Use it when |
|---|---|---|
| Full (default) | 1 to 5 | You want the audit, the fix, and the cleanup |
| Triage | 1 to 4 | You want `MapMental.md` and no code changes |
| Intel only | 1 | You want the risk checklist for your stack |

- **Claude Code.** The skill in `.claude/skills/senior-sec-squad/SKILL.md` is picked up automatically. Run `/senior-sec-squad`, or ask for a security review in plain language. If your version ignores `AGENTS.md`, add `@AGENTS.md` to `CLAUDE.md`.
- **Codex CLI.** Codex reads `AGENTS.md` from the repo root, so opening a session in the project is enough. External skills are called as `$security-audit`, `$codebase-cleanup`, and `$code-dedup` when installed.
- **OpenCode.** `AGENTS.md` is read natively. Copy `SKILL.md` to `.opencode/skills/senior-sec-squad/SKILL.md` if you want the `/senior-sec-squad` command.
- **Cursor.** In Agent mode, `AGENTS.md` applies as a project rule. If your Cursor build supports project skills, copy `SKILL.md` to `.cursor/skills/senior-sec-squad/SKILL.md`. Run remote commands yourself in the integrated terminal after approving them.

## The handoff contract

Every artifact starts with a short header:

```markdown
# HANDOFF — <step>/5
status: OK | STOP | NEEDS_INPUT
artifact: <path>
summary: <1–2 lines>
next: <next agent file | END>
```

`MapMental.md` keeps one block per confirmed finding:

```markdown
## F-01 — <title>
[SEVERITY] Critical
[LOCATION] src/api/users.ts:88
[EVIDENCE] req.query is interpolated into a SQL query with no parameterization; public route. Ref: CWE-89 / OWASP ASVS 5.2.2.
[FIX PLAN] Replace the template string with a parameterized query. Keep searchUsers() signature, status 200, and the {items:[]} shape. Add a regression test with a quote in the input.
```

Order is Critical, then High, then Medium, then alphabetical by `[LOCATION]`. Refuted and uncertain findings never reach the map.

## Rules

1. Defensive work only. No exploits or attack payloads in any artifact.
2. No autonomous remote commands. `ssh`, `scp -i`, and deploy steps are printed and paused until you confirm.
3. Lazy loading. One agent file at a time, never all five.
4. Targeted reads. Grep against checklist patterns instead of re-reading the repository.
5. API contracts stay intact. Signatures, status codes, and response shapes do not change without asking you first.
6. Tests before cleanup. Refactoring runs after the suite is green, and the suite runs again after.

## External skills

| Skill | Used by | If it is missing |
|---|---|---|
| Cloudflare `security-audit` | Agent 2 | Fallback in the agent file: OWASP ASVS, CWE Top 25, STRIDE, taint analysis |
| UnitOneAI `SecuritySkills` | Agent 2 | Same fallback |
| `ponytail/codebase-cleanup` | Agent 5 | Built-in dead-code checklist |
| `nimblesite-code-dedup` | Agent 5 | Built-in duplication checklist |

The flow does not fail when a skill is absent. Each agent file carries the alternative procedure.

## Tweaking it

- Add detection patterns to Agent 1's checklist output for your stack.
- Adjust severity criteria in Agent 3 and the sort order in Agent 4.
- Pin your test runner command in Agent 5 if auto-detection guesses wrong.
- Swap the `scp`/`ssh` example in Agent 5 for your deploy script and keep the approval pause.
- Want real subagent isolation? Mirror the five files into `.claude/agents/` or `.opencode/agents/`. It costs more tokens.

## Questions that come up

**What if nothing is found?** The run ends early. You get an empty `findings-confirmed.md`, a `MapMental.md` that says no findings were confirmed, and no code changes.

**Can the verifier approve an uncertain finding?** No. It goes into an appendix with the question it needs answered, and it never reaches the map.

**Do remote commands ever run on their own?** No. They are printed with the host, key path, destination, and rollback command. The run stops until you confirm.

If you only want the map, start in triage mode. It stops after step 4.
