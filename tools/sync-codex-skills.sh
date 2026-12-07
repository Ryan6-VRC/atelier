#!/usr/bin/env bash
# Create Codex skill discovery links under .agents/skills → .claude/skills.
# Prefer real symlinks on Unix. On Windows Git Bash without symlink privilege,
# run tools/sync-codex-skills.ps1 instead (Directory Junctions).
set -euo pipefail
root="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
src="$root/.claude/skills"
dst="$root/.agents/skills"
[[ -d "$src" ]] || { echo "missing $src" >&2; exit 1; }
mkdir -p "$dst"
# Remove old entries (symlink placeholders from core.symlinks=false are files).
find "$dst" -mindepth 1 -maxdepth 1 -exec rm -rf {} +
for d in "$src"/*/; do
  [[ -d "$d" ]] || continue
  name="$(basename "$d")"
  ln -s "../.claude/skills/$name" "$dst/$name"
  [[ -f "$dst/$name/SKILL.md" ]] || { echo "symlink failed for $name" >&2; exit 1; }
  echo "ok $name"
done
echo "Codex skills linked under $dst"
