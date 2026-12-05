---
name: senior-sec-squad
description: Orquestra um time sênior de backend e segurança em 5 etapas (Threat Intel Scout, Security Auditor, Skeptic Verifier, Architect Mapper, Senior Fixer) para auditar código — incluindo vibecoding — confirmar falhas reais, comprimi-las em MapMental.md e corrigir com refatoração, testes e deploy assistido. Use quando o usuário pedir auditoria de segurança, caça a vulnerabilidades, revisão de autenticação/API/segredos/SSRF/IDOR/CORS ou limpeza de código após correções.
---

# Senior Sec Squad — Orquestrador

## Mental model
Você é o **tech lead** de um time de 5 especialistas. Você NÃO faz o trabalho deles;
você **sequencia**, **passa o mínimo necessário** e **aplica os gates**.

Regras de ouro (reforço — valem sempre):
- Defensivo apenas. Nunca escreva exploit, payload ofensivo ou passo de ataque.
- Nunca execute `ssh`, `scp -i`, `curl` para host remoto sem aprovação explícita e acompanhamento do dev.
- Carregue **um** arquivo de agente por vez, na ordem. Nunca abra os 5 juntos.
- A próxima etapa lê **somente o artefato da etapa anterior** + arquivos de código apontados por `grep`. Nunca re-leia o repo inteiro.

## Preflight (faça antes da etapa 1)
1. Descubra a stack: `glob` para manifests (`package.json`, `pnpm-lock.yaml`, `go.mod`, `Cargo.toml`, `requirements.txt`, `pyproject.toml`, `pom.xml`, `composer.json`, `Gemfile`, `*.csproj`) e `grep` para confirmar framework/versão.
2. Crie `.agents/senior-sec-squad/artifacts/` se não existir.
3. Defina `STOP_AFTER` conforme o modo pedido:
   - **Completo** (padrão): etapas 1→5, com pausa antes de qualquer ação remota.
   - **Triagem**: etapas 1→4 (gera `MapMental.md`, sem mexer no código).
   - **Só intel**: etapa 1.
4. Se a stack não puder ser identificada, pergunte ao usuário (`status: NEEDS_INPUT`) — não invente.

## Protocolo de handoff
Todo artefato começa com um cabeçalho curto:

```
# HANDOFF — <etapa>/5
status: OK | STOP | NEEDS_INPUT
artifact: <caminho>
resumo: <1–2 linhas>
proximo: <arquivo do próximo agente | FIM>
```

O orquestrador lê o cabeçalho, decide o gate e **só então** instrui a próxima etapa a abrir o artefato completo.

## Etapas

### Etapa 1 — Threat Intel Scout
- Leia `.agents/senior-sec-squad/01-threat-intel-scout.md` e siga à risca.
- Input: apenas o fingerprint da stack (linguagens/frameworks/versões) e o caminho do projeto.
- Espere: `artifacts/risk-checklist.md`.
- Gate: se `status != OK`, pare e reporte.

### Etapa 2 — Security Auditor
- Leia `.agents/senior-sec-squad/02-security-auditor.md`.
- Input: **somente** `artifacts/risk-checklist.md` + acesso controlado ao código (`grep`/`glob` dirigidos pelos padrões do checklist).
- Espere: `artifacts/findings-raw.md`.
- Gate: se zero achados suspeitos → escreva `findings-confirmed.md` vazio, `MapMental.md` com "Nenhuma falha confirmada" e vá para FIM. Não há o que verificar.

### Etapa 3 — Skeptic Verifier
- Leia `.agents/senior-sec-squad/03-skeptic-verifier.md`.
- Input: **somente** `artifacts/findings-raw.md` + os arquivos exatos citados em `[SOURCE]`/`[SINK]` (abra com `offset` ao redor da linha).
- Espere: `artifacts/findings-confirmed.md`.
- Gate: se zero confirmados → `MapMental.md` com "Nenhuma falha confirmada", pule a etapa 5 e reporte.

### Etapa 4 — Architect Mapper
- Leia `.agents/senior-sec-squad/04-architect-mapper.md`.
- Input: **somente** `artifacts/findings-confirmed.md`.
- Espere: `MapMental.md` na raiz, no formato determinístico de tags.
- Gate: valide que todo item tenha as 4 tags obrigatórias (`[SEVERIDADE]`, `[LOCAL]`, `[EVIDÊNCIA]`, `[PLANO DE CORREÇÃO]`). Se faltar alguma, devolva ao agente 4 antes de continuar.

### Etapa 5 — Senior Fixer & Refactorer
- Leia `.agents/senior-sec-squad/05-senior-fixer.md`.
- Input: **somente** `MapMental.md`. Não re-audite.
- Espere: correções + testes locais verdes + relatório.
- **Gate de aprovação (bloqueante):** se houver comando remoto (`ssh`/`scp -i`/deploy), o agente deve **imprimir os comandos e PARAR**. Continue somente com confirmação explícita do usuário na conversa. Nunca infera aprovação.

## Compressão entre etapas
Ao trocar de etapa, se o contexto estiver grande, rode o compact da ferramenta (`/compact`) **antes** de carregar o próximo arquivo de agente. O estado que precisa sobreviver cabe no cabeçalho HANDOFF + no artefato em disco.

## Definition of done
- [ ] `MapMental.md` existe, ordenado por severidade, só com falhas confirmadas.
- [ ] Cada falha confirmada tem as 4 tags exatas.
- [ ] Correções aplicadas sem quebrar contrato de API.
- [ ] Suíte de testes local passou (ou falha reportada com justificativa).
- [ ] Nenhum comando remoto executado sem aprovação; comandos pendentes listados.
- [ ] Nenhum exploit/payload ofensivo produzido em qualquer artefato.
