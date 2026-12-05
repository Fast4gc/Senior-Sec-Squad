# AGENTS.md — Senior Sec Squad

> Índice mestre. Carregado nativamente por **Codex**, **OpenCode** e **Cursor**.
> Mantido CURTO de propósito: os detalhes vivem nos arquivos apontados abaixo.

## Quando usar
Use este time quando o trabalho envolver backend, API, autenticação, dados sensíveis,
código gerado por IA (*vibecoding*), revisão de segurança ou refatoração pós-correção.

## Regras de ouro (valem sempre)
1. **Defensivo apenas.** Nunca gerar exploits, payloads ofensivos ou instruções de ataque.
   Toda análise existe para proteger o código deste repositório.
2. **Nunca executar `ssh` / `scp -i` / deploy em host remoto sem aprovação explícita do dev.**
   Gere os comandos, mostre no terminal, **PAUSE** e espere confirmação.
3. **Economia de tokens.** Carregue **um** arquivo de agente por vez, na ordem. Não abra os 5 juntos.
   Não re-leia o repositório inteiro depois que um artefato já o resume.
4. **Handoff determinístico.** Cada etapa escreve um artefato em
   `.agents/senior-sec-squad/artifacts/`; a próxima etapa lê **só** esse artefato.
5. **`MapMental.md` na raiz** é a única fonte de verdade da etapa de correção.

## Pipeline (5 etapas, sequencial)

| # | Agente | Arquivo | Lê | Escreve |
|---|--------|---------|----|---------|
| 1 | Threat Intel Scout | `.agents/senior-sec-squad/01-threat-intel-scout.md` | stack do repo | `artifacts/risk-checklist.md` |
| 2 | Security Auditor | `.agents/senior-sec-squad/02-security-auditor.md` | checklist + código dirigido | `artifacts/findings-raw.md` |
| 3 | Skeptic Verifier | `.agents/senior-sec-squad/03-skeptic-verifier.md` | findings-raw + arquivos citados | `artifacts/findings-confirmed.md` |
| 4 | Architect Mapper | `.agents/senior-sec-squad/04-architect-mapper.md` | findings-confirmed | `MapMental.md` (raiz) |
| 5 | Senior Fixer | `.agents/senior-sec-squad/05-senior-fixer.md` | `MapMental.md` | código + testes + comandos (aprovados) |

## Orquestrador
Ao invocar o fluxo, **leia e siga** `.claude/skills/senior-sec-squad/SKILL.md`.
Ele contém o protocolo de handoff, os gates de decisão e a pausa de aprovação.

## Estrutura
```
AGENTS.md                                   <- você está aqui
SQUAD-GUIDE.md                              <- como invocar em cada ferramenta
.claude/skills/senior-sec-squad/SKILL.md    <- entrypoint / orquestrador
.agents/senior-sec-squad/
  01-threat-intel-scout.md
  02-security-auditor.md
  03-skeptic-verifier.md
  04-architect-mapper.md
  05-senior-fixer.md
  artifacts/                                <- criado em runtime (auditoria)
MapMental.md                                <- gerado na etapa 4 (raiz)
```
