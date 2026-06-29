#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_NAME="mixin-android-device-regression"
SKILL_HOME="${CODEX_HOME:-$HOME/.codex}/skills"
DEST_DIR="$SKILL_HOME/$SKILL_NAME"

mkdir -p "$SKILL_HOME"

if [[ -e "$DEST_DIR" ]]; then
  BACKUP_DIR="${DEST_DIR}.bak.$(date +%Y%m%d%H%M%S)"
  mv "$DEST_DIR" "$BACKUP_DIR"
  echo "Backed up existing skill to $BACKUP_DIR"
fi

cp -R "$ROOT_DIR/$SKILL_NAME" "$DEST_DIR"

echo "Installed $SKILL_NAME to $DEST_DIR"
echo "Restart Codex to pick up the skill."
