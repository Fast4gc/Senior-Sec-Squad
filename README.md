# Senior Sec Squad

> Time sênior de Backend e AppSec em 5 agentes para auditar código — especialmente *vibecoding* — confirmar falhas reais, comprimi-las em `MapMental.md` e corrigir com refatoração, testes e deploy assistido.

**Compatível com:** Claude Code · Codex CLI · OpenCode · Cursor

---

## Descrição

O **Senior Sec Squad** é uma arquitetura de skill multi-agente que transforma uma auditoria de segurança em um pipeline determinístico e barato em tokens. Em vez de carregar um único prompt gigante — ou pedir a cinco agentes que leiam o repositório inteiro — o orquestrador executa cinco especialistas em sequência, e cada etapa repassa **somente** um artefato compacto para a próxima.

O fluxo vai da inteligência de ameaças (o que está sendo explorado *hoje* na stack do projeto) até a correção cirúrgica, passando por uma triagem cética que descarta falsos positivos antes que qualquer código seja tocado. O resultado intermediário é o `MapMental.md`: um mapa de falhas confirmadas em tags determinísticas, otimizado para consumo mínimo de contexto pelo agente corretor.

Dois princípios são inegociáveis:

- **Defensivo apenas.** Nenhum exploit, payload ofensivo ou passo de ataque é produzido em qualquer artefato.
- **Deploy assistido.** Comandos `ssh` / `scp -i` são gerados e **pausados** para aprovação explícita do desenvolvedor — nunca executados autonomamente.

---

## Tópicos cobertos

### 1. Threat Intel (Agent 1)
- Vulnerabilidades de código gerado por IA (*vibecoding*)
- CVEs recentes, GitHub Advisories, NVD e documentação de frameworks
- Segredos hardcoded, `.env` commitado, chaves em logs
- Falhas de autenticação/sessão: JWT (`alg`/`exp`), cookies `HttpOnly`/`Secure`/`SameSite`
- Injeções: SQLi, NoSQLi, command injection, template injection
- SSRF, redirecionamentos abertos, IDOR/BOLA
- CORS reflexivo, CSRF, permissões e IAM/bucket público
- Supply chain: typosquatting, dependency confusion, dependências sem pin
- Mitigadores ausentes: rate limit, timeout, validação de schema, log de PII, mass assignment

### 2. Auditoria estática profunda (Agent 2)
- Rastreamento de fluxo de dados **source → sanitizer → sink**
- Metodologias OWASP ASVS 5.x, CWE Top 25 e STRIDE
- AuthN/AuthZ por rota e ordem de middlewares
- Backdoors acidentais: rotas `/debug`/`/admin`, bypass por `NODE_ENV`, feature flags
- Configuração insegura de storage, containers e headers de segurança

### 3. Triagem de falsos positivos (Agent 3)
- Revisão cética ("Advogado do Diabo") de cada achado
- Verificação de sanitizações, middlewares globais e contexto de execução
- Classificação: `CONFIRMADO` / `REFUTADO` / `INCERTO` — incerto não é aprovado

### 4. Compressão de contexto (Agent 4)
- `MapMental.md` com tags determinísticas: `[SEVERIDADE]`, `[LOCAL]`, `[EVIDÊNCIA]`, `[PLANO DE CORREÇÃO]`
- Ordenação por severidade, plano que preserva contrato de API

### 5. Correção, limpeza e deploy assistido (Agent 5)
- Correção cirúrgica com teste de regressão por falha
- Suíte de testes local (npm/pnpm, pytest, go test, cargo, maven)
- Refatoração: código morto, funções duplicadas, imports órfãos, deps não usadas
- Geração de comandos remotos com pausa de aprovação e rollback

### 6. Engenharia do próprio fluxo
- Handoff determinístico via cabeçalho `HANDOFF`
- Carregamento lazy de arquivos (um agente por vez)
- Gates de parada antecipada quando não há achados
- Fallbacks embutidos quando skills externas não estão instaladas

**Tags sugeridas para publicação:** `security` `appsec` `vibecoding` `ai-generated-code` `code-review` `static-analysis` `owasp` `backend` `refactoring` `claude-code` `codex` `opencode` `cursor` `agents` `skills`

---

## Arquitetura

```
                    ┌──────────────────────────────┐
                    │  AGENTS.md (índice curto)    │
                    │  SKILL.md (orquestrador)     │
                    └──────────────┬───────────────┘
                                   │  HANDOFF
        ┌──────────┬──────────┬────┴────┬──────────┬──────────┐
        ▼          ▼          ▼         ▼          ▼          ▼
   [1] Threat  [2] Security [3] Skeptic [4] Architect  [5] Senior
    Intel       Auditor      Verifier    Mapper         Fixer
        │          │          │         │              │
   risk-       findings-  findings-   MapMental.md   código +
   checklist   raw        confirmed                  testes
        └──────────┴──────────┴─────────┴──────────────┘
                    artefatos em disco = memória do time
```

Cada seta carrega **no máximo um arquivo Markdown curto**. O código-fonte só é aberto nas etapas 2 e 3, por busca dirigida (`grep` com padrões do checklist), e a etapa 5 lê apenas `MapMental.md`.

---

## Estrutura de arquivos

| Arquivo | Papel |
|---|---|
| `AGENTS.md` | Índice mestre; lido nativamente por Codex, OpenCode e Cursor |
| `SQUAD-GUIDE.md` | Guia rápido de invocação em cada ferramenta |
| `.claude/skills/senior-sec-squad/SKILL.md` | Entrypoint do Claude Code e orquestrador canônico |
| `.agents/senior-sec-squad/01-threat-intel-scout.md` | Agent 1 — pesquisa de ameaças |
| `.agents/senior-sec-squad/02-security-auditor.md` | Agent 2 — varredura estática |
| `.agents/senior-sec-squad/03-skeptic-verifier.md` | Agent 3 — triagem cética |
| `.agents/senior-sec-squad/04-architect-mapper.md` | Agent 4 — compressão em `MapMental.md` |
| `.agents/senior-sec-squad/05-senior-fixer.md` | Agent 5 — correção, limpeza, deploy assistido |
| `.agents/senior-sec-squad/artifacts/` | Artefatos de handoff (criados em runtime) |
| `MapMental.md` | Saída da etapa 4, na raiz (criado em runtime) |

---

## Como usar

### Frase universal (qualquer ferramenta)

> Execute o fluxo `senior-sec-squad` neste repositório seguindo `AGENTS.md` e `.claude/skills/senior-sec-squad/SKILL.md`. Modo completo. Pare antes de qualquer comando remoto.

### Modos

| Modo | Etapas | Quando usar |
|---|---|---|
| **Completo** (padrão) | 1 → 5 | Auditoria + correção + limpeza |
| **Triagem** | 1 → 4 | Só gerar o `MapMental.md`, sem alterar código |
| **Só intel** | 1 | Só o checklist de riscos para a stack |

### Por ferramenta

- **Claude Code** — `/senior-sec-squad` (descoberto automaticamente em `.claude/skills/`). Se sua versão não ler `AGENTS.md`, adicione `@AGENTS.md` ao `CLAUDE.md`.
- **Codex CLI** — `AGENTS.md` é lido na raiz; abra a sessão no repo e use a frase universal. Skills externas: `$security-audit`, `$codebase-cleanup`, `$code-dedup`.
- **OpenCode** — `AGENTS.md` nativo; para o comando `/senior-sec-squad`, copie o `SKILL.md` para `.opencode/skills/senior-sec-squad/SKILL.md`.
- **Cursor** — cole a frase no Agent mode; se houver suporte a project skills, copie o `SKILL.md` para `.cursor/skills/senior-sec-squad/SKILL.md`. Execute comandos remotos manualmente no terminal integrado.

Dica: rode `/compact` entre etapas quando o contexto crescer. O estado essencial sobrevive no `HANDOFF` e nos artefatos em disco.

---

## Contrato de handoff

Todo artefato começa com:

```markdown
# HANDOFF — <etapa>/5
status: OK | STOP | NEEDS_INPUT
artifact: <caminho>
resumo: <1–2 linhas>
proximo: <arquivo do próximo agente | FIM>
```

### Formato do `MapMental.md`

```markdown
## F-01 — <título>
[SEVERIDADE] Crítica
[LOCAL] src/api/users.ts:88
[EVIDÊNCIA] Interpolação de req.query em query SQL sem parametrização; rota pública. Ref: CWE-89 / OWASP ASVS 5.2.2.
[PLANO DE CORREÇÃO] Trocar template string por query parametrizada; manter assinatura, status 200 e shape {items:[]}; adicionar teste de regressão.
```

Ordem: **Crítica → Alta → Média**, depois alfabética por `[LOCAL]`. Nada de achados refutados ou incertos entra no mapa.

---

## Guardrails

1. **Defensivo apenas** — nunca gerar exploits ou payloads ofensivos.
2. **Nenhum comando remoto autônomo** — `ssh`/`scp -i`/deploy são impressos, pausados e aprovados pelo dev.
3. **Carregamento lazy** — um arquivo de agente por vez; nunca abrir os cinco juntos.
4. **Leitura dirigida** — `grep`/`glob` com padrões do checklist; nunca re-ler o repo inteiro.
5. **Contrato de API preservado** — assinaturas, status codes e formatos de resposta intactos; mudança de contrato exige pergunta ao usuário.
6. **Testes antes de limpar** — a refatoração só roda depois que a suíte está verde, e roda novamente depois.

---

## Skills externas e fallbacks

| Skill referenciada | Usada por | Se não estiver instalada |
|---|---|---|
| Cloudflare `security-audit` | Agent 2 | Fallback: OWASP ASVS + CWE Top 25 + STRIDE + taint analysis |
| UnitOneAI `SecuritySkills` | Agent 2 | Mesmo fallback embutido no `.md` |
| `ponytail/codebase-cleanup` | Agent 5 | Checklist embutido de código morto |
| `nimblesite-code-dedup` | Agent 5 | Checklist embutido de duplicatas |

O fluxo **nunca falha** por falta de skill externa: cada arquivo de agente traz o procedimento alternativo.

---

## Personalização

- **Adicionar vetores:** edite a tabela de saída do Agent 1 (`risk-checklist.md`) com novos padrões de `grep` para a sua stack.
- **Mudar severidades:** ajuste os critérios do Agent 3 e a ordenação do Agent 4.
- **Outro runner de testes:** o Agent 5 detecta automaticamente; você pode fixar o comando no texto dele.
- **Deploy próprio:** substitua o exemplo de `scp`/`ssh` no Agent 5 pelo seu script, mantendo a pausa de aprovação.
- **Isolamento real de agentes:** espelhe os 5 `.md` em `.claude/agents/` ou `.opencode/agents/` se quiser subagents em vez de leitura sequencial (custo maior em tokens).

---

## FAQ

**Por que não um único prompt grande?**
Porque cada etapa reprocessaria o mesmo código. Com artefatos em disco, o contexto da etapa 5 é o `MapMental.md` — alguns poucos kilobytes — em vez do repositório inteiro.

**O que acontece se não houver falhas?**
O fluxo encerra cedo: `findings-confirmed.md` vazio, `MapMental.md` com `Nenhuma falha confirmada.` e nenhuma alteração de código.

**O Agent 3 pode aprovar um "incerto"?**
Não. `INCERTO` vai para um apêndice com a pergunta ao orquestrador e **não** segue para o mapa.

**Os comandos remotos são executados?**
Não. Eles são impressos prontos para copiar, com host, chave, destino e rollback, e o fluxo para até você confirmar explicitamente.

---

## Contribuindo

Ajustes são bem-vindos — especialmente novos padrões de detecção para stacks específicas (Go, Rust, Django, Spring, Next.js). Ao alterar um agente, mantenha o contrato de saída dele intacto para não quebrar o handoff com a etapa seguinte.
