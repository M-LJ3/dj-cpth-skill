#!/usr/bin/env bash
# Install the dj-cpth skill for Claude Code and Codex.
# Copies dj-cpth/ into each tool's user skill directory.
#   Claude Code : ~/.claude/skills/dj-cpth
#   Codex       : ~/.agents/skills/dj-cpth  (current location)
#                 ~/.codex/skills/dj-cpth  (legacy location, still read)
# Usage: ./install.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$SCRIPT_DIR/dj-cpth"

if [ ! -f "$SRC/SKILL.md" ]; then
  echo "error: $SRC/SKILL.md not found. Run this script from the repo root." >&2
  exit 1
fi

install_to() {
  local dest="$1"
  mkdir -p "$(dirname "$dest")"
  rm -rf "$dest"
  cp -r "$SRC" "$dest"
  echo "installed -> $dest"
}

install_to "$HOME/.claude/skills/dj-cpth"
install_to "$HOME/.agents/skills/dj-cpth"
install_to "$HOME/.codex/skills/dj-cpth"

echo "done. Restart Claude Code / Codex, then invoke the skill:"
echo "  Claude Code: /dj-cpth"
echo "  Codex:       \$dj-cpth"
