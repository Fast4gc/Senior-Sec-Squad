# Guia rápido — como invocar o Senior Sec Squad

## Frase universal (funciona em qualquer ferramenta)
> Execute o fluxo `senior-sec-squad` neste repositório seguindo `AGENTS.md` e
> `.claude/skills/senior-sec-squad/SKILL.md`. Modo completo. Pare antes de qualquer comando remoto.

Variações de modo:
- **Triagem:** "... até a etapa 4 (gerar `MapMental.md`), sem alterar código."
- **Só intel:** "... apenas a etapa 1 (`risk-checklist`)."

Dica de tokens: entre etapas, rode o compact da ferramenta (`/compact`) **antes** de carregar o próximo arquivo de agente.

## Instalar (global ou local)

```bash
./install.sh                       # detecta agentes, instala no projeto
./install.sh -g                    # instala para o usuário
./install.sh -g -a claude,codex     # agentes específicos
./install.sh -p -a opencode        # só no projeto atual
./install.sh --link                # symlink: git pull atualiza
./install.sh --uninstall -a all -y # remove
```

No Windows: `.\install.ps1`, `.\install.ps1 -Global -Agent claude,codex`.

Sem clonar: `curl -fsSL https://raw.githubusercontent.com/Fast4gc/senior-sec-squad/main/install.sh | bash -s -- -g -a claude`

Outras opções: `npx skills add Fast4gc/senior-sec-squad`, plugin do Claude Code (`/plugin marketplace add Fast4gc/senior-sec-squad`) ou o pacote `dist/senior-sec-squad.skill` gerado por `./scripts/package.sh`.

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
- Use `./install.sh -a opencode` (ou `-g -a opencode`) para instalar em `.opencode/skills/` ou `~/.config/opencode/skills/`; o comando `/senior-sec-squad` fica disponível na sessão seguinte.
- O orquestrador usa só leitura/escrita de arquivos + grep — compatível com o runtime local.
- Subagents opcionais em `.opencode/agents/` com o conteúdo dos 5 `.md`.

## Cursor
- Em Agent/Ask mode, `AGENTS.md` é aplicado como regra do projeto; cole a frase universal no chat.
- Use `./install.sh -a cursor` para instalar em `.cursor/skills/` e chame `/senior-sec-squad`.
- Revise os diffs na UI e **execute os comandos remotos manualmente no terminal integrado**, após aprovação.

## O que esperar no final
- `MapMental.md` na raiz (4 tags por falha confirmada).
- Código corrigido + testes locais passando.
- Nenhum exploit gerado; nenhum `ssh`/`scp` executado sem seu OK explícito.
