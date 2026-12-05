# senior-sec-squad

Time sênior de Backend e AppSec em 5 agentes: inteligência de ameaças → auditoria estática → triagem cética → `MapMental.md` → correção, limpeza e deploy assistido.

**Compatível com:** Claude Code · Codex CLI · OpenCode · Cursor

## Tópicos

- Vibecoding: segredos, auth/JWT, SQLi/NoSQLi, SSRF, IDOR, CORS/CSRF, permissões
- Auditoria source → sanitizer → sink (OWASP ASVS, CWE Top 25, STRIDE)
- Triagem de falsos positivos com refutação ativa de cada achado
- Compressão de contexto em `MapMental.md` com 4 tags determinísticas
- Correção cirúrgica com teste de regressão e preservação de contrato de API
- Limpeza de código morto e duplicatas
- Deploy assistido: comandos `ssh`/`scp -i` gerados e pausados para aprovação

## Uso

`/senior-sec-squad` no Claude Code, ou em qualquer ferramenta:

> Execute o fluxo `senior-sec-squad` neste repositório seguindo `AGENTS.md` e `.claude/skills/senior-sec-squad/SKILL.md`. Pare antes de qualquer comando remoto.

Documentação completa, arquitetura, contratos de handoff, FAQ e personalização: **`README.md` na raiz do projeto**.
