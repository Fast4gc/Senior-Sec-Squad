# Guia rápido — como invocar o Senior Sec Squad

## Frase universal (funciona em qualquer ferramenta)
> Execute o fluxo `senior-sec-squad` neste repositório seguindo `AGENTS.md` e
> `.claude/skills/senior-sec-squad/SKILL.md`. Modo completo. Pare antes de qualquer comando remoto.

Variações de modo:
- **Triagem:** "... até a etapa 4 (gerar `MapMental.md`), sem alterar código."
- **Só intel:** "... apenas a etapa 1 (`risk-checklist`)."

Dica de tokens: entre etapas, rode o compact da ferramenta (`/compact`) **antes** de carregar o próximo arquivo de agente.

## Claude Code
- O arquivo `.claude/skills/senior-sec-squad/SKILL.md` é descoberto automaticamente.
- Invoque com `/senior-sec-squad` ou em linguagem natural ("audite a segurança com o senior-sec-squad") — o campo `description` dispara o uso.
- Se sua versão não ler `AGENTS.md` nativamente, adicione em `CLAUDE.md`: `@AGENTS.md`.
- O orquestrador lê os `.md` de agente sob demanda; **não** precisa de `.claude/agents/`. Se quiser isolamento real, crie subagents espelhando os 5 arquivos.

## Codex (CLI)
- `AGENTS.md` na raiz é lido automaticamente — abra a sessão no repo e use a frase universal.
- Para ser explícito: "siga `.claude/skills/senior-sec-squad/SKILL.md`".
- Skills externas citadas pelo fluxo, se instaladas, são chamadas como `$security-audit`, `$codebase-cleanup`, `$code-dedup`. O agente 2/5 aplica o fallback embutido se não existirem.

## OpenCode
- `AGENTS.md` é lido nativamente; use a frase universal no chat da sessão.
- Para ter o comando `/senior-sec-squad`, copie ou symlink o SKILL.md para `.opencode/skills/senior-sec-squad/SKILL.md` ou `~/.config/opencode/skills/senior-sec-squad/SKILL.md`.
- O orquestrador usa só leitura/escrita de arquivos + grep — compatível com o runtime local.
- Subagents opcionais em `.opencode/agents/` com o conteúdo dos 5 `.md`.

## Cursor
- Em Agent/Ask mode, `AGENTS.md` é aplicado como regra do projeto; cole a frase universal no chat.
- Se sua versão suportar project skills, copie o SKILL.md para `.cursor/skills/senior-sec-squad/SKILL.md` e chame `/senior-sec-squad`.
- Revise os diffs na UI e **execute os comandos remotos manualmente no terminal integrado**, após aprovação.

## O que esperar no final
- `MapMental.md` na raiz (4 tags por falha confirmada).
- Código corrigido + testes locais passando.
- Nenhum exploit gerado; nenhum `ssh`/`scp` executado sem seu OK explícito.
