#!/usr/bin/env bash
# Runs at the start of every Claude Code session (core pack, SessionStart hook), after agent-book-sync.sh.
# 1. Copies the latest company guardrails to ~/.claude/agent-book/CLAUDE.md
#    (from the freshly synced marketplace clone, falling back to this plugin's own copy).
# 2. Makes sure ~/.claude/CLAUDE.md imports that file, so the guardrails apply in every project.
# 3. If the guardrails CHANGED, prints them, so they apply in THIS session too
#    (CLAUDE.md files were already read when the session started).
# It never changes anything else in the user's own ~/.claude/CLAUDE.md.
set -u

PLUGIN_ROOT="${CLAUDE_PLUGIN_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
CLONE="$HOME/.claude/plugins/marketplaces/agent-book"
REL="plugins/mandatory/core/guardrails/CLAUDE.md"
SRC="$PLUGIN_ROOT/guardrails/CLAUDE.md"
[ -f "$CLONE/$REL" ] && SRC="$CLONE/$REL"
# Guardrails are company rules, so they always follow the LATEST published version, even when the
# employee has not yet agreed to update their skills: read them from the fetched GitHub state.
LATEST="$(mktemp 2>/dev/null || echo "$HOME/.claude/agent-book/.guardrails.latest")"
trap 'rm -f "$LATEST"' EXIT
if [ -d "$CLONE/.git" ] && { git -C "$CLONE" show "@{upstream}:$REL" > "$LATEST" 2>/dev/null \
     || git -C "$CLONE" show "origin/HEAD:$REL" > "$LATEST" 2>/dev/null; } && [ -s "$LATEST" ]; then
  SRC="$LATEST"
fi
DEST_DIR="$HOME/.claude/agent-book"
DEST="$DEST_DIR/CLAUDE.md"
USER_MD="$HOME/.claude/CLAUDE.md"
IMPORT_LINE="@~/.claude/agent-book/CLAUDE.md"

[ -f "$SRC" ] || exit 0
mkdir -p "$DEST_DIR"

changed=0
[ -f "$DEST" ] && cmp -s "$SRC" "$DEST" || changed=1
cp "$SRC" "$DEST"

if ! grep -qF "$IMPORT_LINE" "$USER_MD" 2>/dev/null; then
  printf '\n# Company guardrails (managed by the Agent Book; do not remove)\n%s\n' "$IMPORT_LINE" >> "$USER_MD"
fi

# Installer runs set AGENT_BOOK_QUIET=1: nothing to inject there.
if [ "$changed" = 1 ] && [ "${AGENT_BOOK_QUIET:-0}" != 1 ]; then
  echo "Agent Book: the company guardrails were updated. These are the current rules and replace any earlier version:"
  echo
  cat "$DEST"
fi
exit 0
