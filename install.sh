#!/usr/bin/env bash
# senior-sec-squad — instalador para macOS/Linux
# Instala a skill de forma global (por usuário) ou local (projeto atual).
set -euo pipefail

SKILL_NAME="senior-sec-squad"
REPO="${REPO:-Fast4gc/senior-sec-squad}"
BRANCH="${BRANCH:-main}"
MODE="local"
AGENTS=()
LINK=0
UNINSTALL=0
CUSTOM_PATH=""
DRY_RUN=0
YES=0
TMP_DIR=""
SRC_ROOT=""

usage() {
  cat <<'EOF'
senior-sec-squad — instalador (macOS/Linux)

Uso:
  ./install.sh [opcoes]

Opcoes:
  -g, --global            Instala para o usuario (~/.claude, ~/.codex, ...)
  -p, --project           Instala no projeto atual (padrao)
  -a, --agent LISTA       claude,codex,cursor,opencode,universal (separados por virgula)
      --all               Todos os agentes suportados
      --link              Symlink para o repo: atualiza com git pull
      --uninstall         Remove a skill dos destinos escolhidos
      --path DIR          Destino customizado (substitui os caminhos dos agentes)
      --repo OWNER/REPO   Repo para download quando nao ha copia local
      --branch NOME       Branch do download (padrao: main)
      --dry-run           Mostra o que faria sem escrever
  -y, --yes               Sem confirmacao na desinstalacao
  -h, --help              Esta ajuda

Exemplos:
  ./install.sh                              # agentes detectados, no projeto
  ./install.sh -g                            # global, agentes detectados
  ./install.sh -g -a claude,codex            # global, so Claude Code e Codex
  ./install.sh -p -a opencode                # so no projeto atual
  ./install.sh --link                        # symlink (git pull atualiza)
  ./install.sh --uninstall -a all -y         # remove tudo
  curl -fsSL https://raw.githubusercontent.com/Fast4gc/senior-sec-squad/main/install.sh \
    | bash -s -- -g -a claude
EOF
}

log() { printf '[install] %s\n' "$*"; }
die() { printf '[install] erro: %s\n' "$*" >&2; exit 1; }

cleanup() {
  if [ -n "$TMP_DIR" ] && [ -d "$TMP_DIR" ]; then
    rm -rf "$TMP_DIR"
  fi
  return 0
}
trap cleanup EXIT

while [ $# -gt 0 ]; do
  case "$1" in
    -g|--global) MODE="global"; shift ;;
    -p|--project|--local) MODE="local"; shift ;;
    -a|--agent)
      shift; [ $# -gt 0 ] || die "--agent precisa de uma lista"
      IFS=',' read -ra _agents <<< "$1"
      for _a in "${_agents[@]}"; do
        if [ "$_a" = "all" ]; then
          AGENTS+=(claude codex cursor opencode universal)
        else
          AGENTS+=("$_a")
        fi
      done
      shift ;;
    --all) AGENTS+=(claude codex cursor opencode universal); shift ;;
    --link) LINK=1; shift ;;
    --uninstall) UNINSTALL=1; shift ;;
    --path) shift; [ $# -gt 0 ] || die "--path precisa de um diretorio"; CUSTOM_PATH="$1"; shift ;;
    --repo) shift; [ $# -gt 0 ] || die "--repo precisa de OWNER/REPO"; REPO="$1"; shift ;;
    --branch) shift; [ $# -gt 0 ] || die "--branch precisa de um nome"; BRANCH="$1"; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    -y|--yes) YES=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) die "opcao desconhecida: $1 (use --help)" ;;
  esac
done

find_source() {
  local here=""
  if [ -n "${BASH_SOURCE[0]:-}" ]; then
    here="$(cd "$(dirname "${BASH_SOURCE[0]}")" 2>/dev/null && pwd)" || here=""
  fi
  if [ -n "$here" ] && [ -f "$here/skills/$SKILL_NAME/SKILL.md" ]; then
    SRC_ROOT="$here"; printf '%s\n' "$here/skills/$SKILL_NAME"; return
  fi
  if [ -n "$here" ] && [ -f "$here/SKILL.md" ] && [ -d "$here/agents" ]; then
    SRC_ROOT="$here"; printf '%s\n' "$here"; return
  fi
  if [ -f "$PWD/skills/$SKILL_NAME/SKILL.md" ]; then
    SRC_ROOT="$PWD"; printf '%s\n' "$PWD/skills/$SKILL_NAME"; return
  fi

  log "fonte local nao encontrada; baixando $REPO@$BRANCH"
  TMP_DIR="$(mktemp -d)"
  local url="https://github.com/$REPO/archive/refs/heads/$BRANCH.tar.gz"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$url" | tar -xz -C "$TMP_DIR" --strip-components=1
  elif command -v wget >/dev/null 2>&1; then
    wget -qO- "$url" | tar -xz -C "$TMP_DIR" --strip-components=1
  else
    die "curl ou wget sao necessarios para instalar sem clonar o repo"
  fi
  [ -f "$TMP_DIR/skills/$SKILL_NAME/SKILL.md" ] || die "o repo nao contem skills/$SKILL_NAME/"
  SRC_ROOT="$TMP_DIR"; printf '%s\n' "$TMP_DIR/skills/$SKILL_NAME"
}

detect_agents() {
  local found=()
  if [ "$MODE" = "global" ]; then
    [ -d "$HOME/.claude" ] && found+=(claude)
    [ -d "$HOME/.codex" ] && found+=(codex)
    [ -d "$HOME/.cursor" ] && found+=(cursor)
    [ -d "$HOME/.config/opencode" ] && found+=(opencode)
  else
    [ -d "$PWD/.claude" ] && found+=(claude)
    [ -d "$PWD/.agents" ] && found+=(codex)
    [ -d "$PWD/.cursor" ] && found+=(cursor)
    [ -d "$PWD/.opencode" ] && found+=(opencode)
  fi
  if [ ${#found[@]} -eq 0 ]; then
    found=(claude codex cursor opencode)
  fi
  printf '%s\n' "${found[@]}"
}

target_for() {
  local agent="$1" root="$HOME"
  [ "$MODE" = "local" ] && root="$PWD"
  case "$agent" in
    claude) printf '%s\n' "$root/.claude/skills/$SKILL_NAME" ;;
    codex)
      if [ "$MODE" = "global" ]; then printf '%s\n' "$HOME/.codex/skills/$SKILL_NAME"
      else printf '%s\n' "$PWD/.agents/skills/$SKILL_NAME"; fi ;;
    cursor) printf '%s\n' "$root/.cursor/skills/$SKILL_NAME" ;;
    opencode)
      if [ "$MODE" = "global" ]; then printf '%s\n' "$HOME/.config/opencode/skills/$SKILL_NAME"
      else printf '%s\n' "$PWD/.opencode/skills/$SKILL_NAME"; fi ;;
    universal) printf '%s\n' "$root/.agents/skills/$SKILL_NAME" ;;
    *) die "agente desconhecido: $agent" ;;
  esac
}

if [ ${#AGENTS[@]} -eq 0 ]; then
  while IFS= read -r line; do AGENTS+=("$line"); done < <(detect_agents)
fi
if [ -n "$CUSTOM_PATH" ] && [ ${#AGENTS[@]} -gt 1 ]; then
  log "aviso: --path com varios agentes instala todos no mesmo destino"
fi

if [ "$UNINSTALL" -eq 1 ] && [ "$DRY_RUN" -eq 0 ] && [ "$YES" -eq 0 ]; then
  printf '[install] remover a skill de %s destino(s)? [y/N] ' "${#AGENTS[@]}"
  read -r answer
  case "$answer" in
    y|Y|yes|YES|sim|SIM) ;;
    *) log "cancelado"; exit 0 ;;
  esac
fi

if [ "$UNINSTALL" -eq 0 ]; then
  SRC="$(find_source)"
else
  SRC=""
fi

for agent in "${AGENTS[@]}"; do
  if [ -n "$CUSTOM_PATH" ]; then target="$CUSTOM_PATH"; else target="$(target_for "$agent")"; fi

  if [ "$UNINSTALL" -eq 1 ]; then
    log "$agent: remover $target"
    if [ "$DRY_RUN" -eq 0 ]; then
      if [ -e "$target" ] || [ -L "$target" ]; then rm -rf "$target"; fi
    fi
    continue
  fi

  if [ "$LINK" -eq 1 ]; then
    log "$agent: linkar $target -> $SRC"
    if [ "$DRY_RUN" -eq 0 ]; then
      mkdir -p "$(dirname "$target")"
      ln -sfn "$SRC" "$target"
    fi
  else
    log "$agent: copiar $SRC -> $target"
    if [ "$DRY_RUN" -eq 0 ]; then
      mkdir -p "$target"
      cp -R "$SRC/." "$target/"
    fi
  fi
done

if [ "$UNINSTALL" -eq 0 ] && [ "$DRY_RUN" -eq 0 ]; then
  # Layout canonico: os cinco agentes e a pasta de artefatos na raiz do projeto/usuario.
  AGENT_ROOT="$HOME"
  [ "$MODE" = "local" ] && AGENT_ROOT="$PWD"
  mkdir -p "$AGENT_ROOT/.agents/senior-sec-squad/artifacts"
  cp "$SRC/agents/"*.md "$AGENT_ROOT/.agents/senior-sec-squad/"

  if [ "$MODE" = "local" ] && [ -f "$SRC_ROOT/AGENTS.md" ] && [ ! -f "$PWD/AGENTS.md" ]; then
    cp "$SRC_ROOT/AGENTS.md" "$PWD/AGENTS.md"
    log "AGENTS.md criado na raiz do projeto"
  fi
fi

log "concluido. Reinicie o agente ou abra uma nova sessao para carregar a skill."
