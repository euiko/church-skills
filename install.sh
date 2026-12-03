#!/usr/bin/env bash
set -euo pipefail

TARGET="all"
SCOPE="global"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE_DIR="$(dirname "$SCRIPT_DIR")"
LINK=0
DRY_RUN=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target) TARGET="$2"; shift 2 ;;
    --scope) SCOPE="$2"; shift 2 ;;
    --workspace) WORKSPACE_DIR="$2"; shift 2 ;;
    --link) LINK=1; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help)
      echo "Usage: ./install.sh [--target all|antigravity|opencode] [--scope global|workspace] [--workspace DIR] [--link] [--dry-run]"
      exit 0
      ;;
    *) echo "Unknown argument: $1" >&2; exit 1 ;;
  esac
done

SKILLS_SRC="$SCRIPT_DIR/skills"
if [[ ! -d "$SKILLS_SRC" ]]; then
  echo "Skills directory not found: $SKILLS_SRC" >&2
  exit 1
fi

declare -a DEST_ROOTS=()
if [[ "$TARGET" == "all" || "$TARGET" == "antigravity" ]]; then
  if [[ "$SCOPE" == "global" ]]; then
    DEST_ROOTS+=("Antigravity (Global)|$HOME/.gemini/config/skills")
  else
    DEST_ROOTS+=("Antigravity (Workspace)|$WORKSPACE_DIR/.agents/skills")
  fi
fi

if [[ "$TARGET" == "all" || "$TARGET" == "opencode" ]]; then
  if [[ "$SCOPE" == "global" ]]; then
    DEST_ROOTS+=("OpenCode (Global)|$HOME/.config/opencode/skills")
  else
    DEST_ROOTS+=("OpenCode (Workspace)|$WORKSPACE_DIR/.opencode/skills")
  fi
fi

for entry in "${DEST_ROOTS[@]}"; do
  NAME="${entry%%|*}"
  ROOT="${entry#*|}"
  echo "=== Installing to $NAME: $ROOT ==="
  [[ $DRY_RUN -eq 0 ]] && mkdir -p "$ROOT"
  for sd in "$SKILLS_SRC"/*/; do
    skill_name="$(basename "$sd")"
    dst="$ROOT/$skill_name"
    if [[ $DRY_RUN -eq 1 ]]; then
      mode=$([[ $LINK -eq 1 ]] && echo "SYMLINK" || echo "COPY")
      echo "  [DryRun][$mode] $sd -> $dst"
      continue
    fi
    rm -rf "$dst"
    if [[ $LINK -eq 1 ]]; then
      ln -s "${sd%/}" "$dst"
      echo "  [Linked] $skill_name -> $dst"
    else
      cp -r "${sd%/}" "$dst"
      echo "  [Copied] $skill_name -> $dst"
    fi
  done
done

echo "Done."
