# Senior Sec Squad

Um time de Backend e AppSec com cinco agentes para revisão de código. Ele pesquisa o que está quebrando na sua stack, audita o código, descarta os achados que não resistem a uma revisão e corrige os que sobram. Comandos remotos esperam sua aprovação no chat.

Funciona com Claude Code, Codex CLI, OpenCode e Cursor. Versão em inglês: [README.md](README.md).

## Por que isso existe

Código escrito por assistente falha de formas repetidas e chatas: um token em log, uma query montada por interpolação, um ID que qualquer usuário altera. Os mesmos erros aparecem de projeto em projeto, e são baratos de pegar quando você sabe onde olhar.

Onde a maioria das configurações gasta contexto é na revisão. Cinco agentes lendo o repositório inteiro cinco vezes queimam a janela antes de alguém escrever a correção. Aqui cada agente recebe uma entrada curta e entrega uma saída curta. O agente corretor nunca vê a auditoria bruta. Ele vê um mapa pequeno, com os problemas confirmados, a linha exata e a mudança exata.

Duas regras não mudam. Nada no pipeline produz exploit ou payload ofensivo. Nada roda em host remoto antes de você aprovar o comando.

## O que o fluxo cobre

**Pesquisa de ameaças.** CVEs recentes, GitHub Advisories, documentação de segurança dos frameworks e os modos de falha que aparecem em código de IA: segredos hardcoded, JWT mal validado, SQLi e NoSQLi, command e template injection, SSRF, IDOR, CORS permissivo, CSRF ausente, IAM amplo, dependências sem pin, rate limit e timeout faltando.

**Auditoria estática.** Fluxo de dados da source até o sink, com o sanitizador no meio. Auth e checagem de tenant em cada rota, ordem de middlewares, rotas debug em produção, segredos em logs, storage e containers mal configurados. O método vem das skills Cloudflare `security-audit` e UnitOneAI `SecuritySkills`, com OWASP ASVS, CWE Top 25 e STRIDE como fallback quando elas não estão instaladas.

**Falsos positivos.** Todo achado é contestado antes de ser aceito. O verificador procura validação, middleware global, valores controlados pelo servidor, código só de dev, sinks seguros e autorização feita em outra camada. O que ele não consegue descartar fica marcado como incerto e para ali.

**Compressão de contexto.** Os achados confirmados viram `MapMental.md`, com quatro tags por item: severidade, arquivo e linha, evidência e a correção exata. O plano diz o que muda, o que precisa continuar compatível e qual teste prova a mudança.

**Correção e limpeza.** Edições cirúrgicas, cada uma com teste de regressão. A suíte local fica verde antes de qualquer refatoração, e só então saem código morto e funções duplicadas. Comandos de deploy remoto são impressos para você executar.

## Como uma execução funciona

```
    AGENTS.md (índice curto)  +  SKILL.md (orquestrador)
                         |
              um artefato HANDOFF por vez
                         |
   +---------+----------+----------+----------+
   |         |          |          |          |
  1 Scout   2 Auditor  3 Verifier  4 Mapper  5 Fixer
     |         |          |          |          |
  risk-     findings-  findings-   MapMental  código, testes,
  checklist raw        confirmed   .md        comandos pendentes
```

As etapas 2 e 3 são as únicas que abrem arquivos de código, e fazem isso por grep dirigido com os padrões do checklist. A etapa 5 lê só `MapMental.md`. Se o contexto crescer, rode `/compact` antes de carregar o próximo arquivo de agente.

A execução pode terminar antes. Sem suspeitos na etapa 2, ou sem confirmados na etapa 3, você recebe um `MapMental.md` dizendo isso e nenhuma alteração de código.

## Arquivos

| Arquivo | Papel |
|---|---|
| `AGENTS.md` | Índice mestre curto, lido nativamente por Codex, OpenCode e Cursor |
| `SQUAD-GUIDE.md` | Guia de invocação para cada ferramenta |
| `.claude/skills/senior-sec-squad/SKILL.md` | Entrypoint do Claude Code e orquestrador canônico |
| `.agents/senior-sec-squad/01-threat-intel-scout.md` | Agente 1, pesquisa de ameaças |
| `.agents/senior-sec-squad/02-security-auditor.md` | Agente 2, auditoria estática |
| `.agents/senior-sec-squad/03-skeptic-verifier.md` | Agente 3, triagem cética |
| `.agents/senior-sec-squad/04-architect-mapper.md` | Agente 4, compressão em `MapMental.md` |
| `.agents/senior-sec-squad/05-senior-fixer.md` | Agente 5, correções, limpeza e deploy assistido |
| `.agents/senior-sec-squad/artifacts/` | Artefatos de handoff, criados em runtime |
| `MapMental.md` | Saída da etapa 4 na raiz, criada em runtime |

## Como usar

Cole isso em qualquer uma das quatro ferramentas:

> Execute o fluxo `senior-sec-squad` neste repositório seguindo `AGENTS.md` e `.claude/skills/senior-sec-squad/SKILL.md`. Modo completo. Pare antes de qualquer comando remoto.

| Modo | Etapas | Quando usar |
|---|---|---|
| Completo (padrão) | 1 a 5 | Você quer auditoria, correção e limpeza |
| Triagem | 1 a 4 | Você quer o `MapMental.md` sem mudanças no código |
| Só intel | 1 | Você quer só o checklist de riscos da stack |

- **Claude Code.** A skill em `.claude/skills/senior-sec-squad/SKILL.md` é descoberta automaticamente. Rode `/senior-sec-squad` ou peça a revisão em linguagem natural. Se sua versão ignorar `AGENTS.md`, adicione `@AGENTS.md` ao `CLAUDE.md`.
- **Codex CLI.** O Codex lê `AGENTS.md` da raiz, então abrir uma sessão no projeto basta. Skills externas são chamadas como `$security-audit`, `$codebase-cleanup` e `$code-dedup` quando instaladas.
- **OpenCode.** `AGENTS.md` é lido nativamente. Copie `SKILL.md` para `.opencode/skills/senior-sec-squad/SKILL.md` se quiser o comando `/senior-sec-squad`.
- **Cursor.** No Agent mode, `AGENTS.md` vale como regra do projeto. Se sua versão suportar project skills, copie `SKILL.md` para `.cursor/skills/senior-sec-squad/SKILL.md`. Execute os comandos remotos no terminal integrado, depois de aprová-los.

## O contrato de handoff

Todo artefato começa com um cabeçalho curto:

```markdown
# HANDOFF — <etapa>/5
status: OK | STOP | NEEDS_INPUT
artifact: <caminho>
resumo: <1–2 linhas>
proximo: <arquivo do próximo agente | FIM>
```

O `MapMental.md` mantém um bloco por falha confirmada:

```markdown
## F-01 — <título>
[SEVERIDADE] Crítica
[LOCAL] src/api/users.ts:88
[EVIDÊNCIA] req.query interpolada em query SQL sem parametrização; rota pública. Ref: CWE-89 / OWASP ASVS 5.2.2.
[PLANO DE CORREÇÃO] Trocar a template string por query parametrizada. Manter assinatura de searchUsers(), status 200 e shape {items:[]}. Adicionar teste de regressão com aspas no input.
```

A ordem é Crítica, Alta, Média, depois alfabética por `[LOCAL]`. Achados refutados e incertos nunca entram no mapa.

## Regras

1. Trabalho defensivo apenas. Nada de exploits ou payloads ofensivos em artefato algum.
2. Nenhum comando remoto autônomo. `ssh`, `scp -i` e deploy são impressos e pausados até sua confirmação.
3. Carregamento sob demanda. Um arquivo de agente por vez, nunca os cinco juntos.
4. Leitura dirigida. Use grep com os padrões do checklist em vez de reler o repositório.
5. Contratos de API intactos. Assinaturas, status codes e formatos de resposta não mudam sem perguntar primeiro.
6. Testes antes da limpeza. Refatoração só com a suíte verde, e a suíte roda de novo depois.

## Skills externas

| Skill | Usada por | Se não estiver instalada |
|---|---|---|
| Cloudflare `security-audit` | Agente 2 | Fallback no arquivo do agente: OWASP ASVS, CWE Top 25, STRIDE, análise de taint |
| UnitOneAI `SecuritySkills` | Agente 2 | Mesmo fallback |
| `ponytail/codebase-cleanup` | Agente 5 | Checklist embutido de código morto |
| `nimblesite-code-dedup` | Agente 5 | Checklist embutido de duplicatas |

O fluxo não falha quando uma skill falta. Cada arquivo de agente traz o procedimento alternativo.

## Ajustes

- Adicione padrões de detecção na saída do checklist do Agente 1 para a sua stack.
- Ajuste os critérios de severidade no Agente 3 e a ordenação no Agente 4.
- Fixe o comando do seu test runner no Agente 5 se a detecção automática errar.
- Troque o exemplo de `scp`/`ssh` no Agente 5 pelo seu script de deploy, mantendo a pausa de aprovação.
- Quer isolamento real de subagents? Espelhe os cinco arquivos em `.claude/agents/` ou `.opencode/agents/`. Custa mais tokens.

## Perguntas que aparecem

**E se nada for encontrado?** A execução termina antes. Você recebe um `findings-confirmed.md` vazio, um `MapMental.md` dizendo que nada foi confirmado e nenhuma mudança de código.

**O verificador pode aprovar um incerto?** Não. Vai para um apêndice com a pergunta que precisa ser respondida e nunca chega ao mapa.

**Comandos remotos rodam sozinhos?** Não. São impressos com host, caminho da chave, destino e rollback. A execução para até você confirmar.

Se você quer só o mapa, comece pelo modo triagem. Ele para na etapa 4.
