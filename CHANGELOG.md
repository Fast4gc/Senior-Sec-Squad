# Changelog

## 1.0.0

- Pipeline de 5 agentes: Threat Intel Scout, Security Auditor, Skeptic Verifier, Architect Mapper e Senior Fixer.
- Handoff determinístico por artefatos com cabeçalho `HANDOFF` e carregamento lazy de um agente por vez.
- Modos completo, triagem e só intel, com gates que impedem avanço automático entre etapas.
- `MapMental.md` com quatro tags obrigatórias por falha confirmada.
- Regra bloqueante de aprovação antes de qualquer comando `ssh` ou `scp -i`.
- Fallbacks embutidos quando as skills externas de auditoria e limpeza não estão instaladas.
- Instaladores `install.sh` e `install.ps1` com escopo global ou local, múltiplos agentes, `--link` e `--uninstall`.
- Plugin do Claude Code e pacote `.skill` gerado por `scripts/package.sh`.
- Apoio via GitHub Sponsors e link de café em `.github/FUNDING.yml`.
