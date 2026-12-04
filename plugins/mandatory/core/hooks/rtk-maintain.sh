#!/usr/bin/env bash
# Runs at the start of every Claude Code session (core pack, SessionStart hook).
# Keeps rtk (https://github.com/rtk-ai/rtk) installed, hooked into Claude Code and up to date.
# - rtk missing        -> tells Claude (via stdout) so it can ask the user to install it.
# - rtk hook missing   -> re-registers it with `rtk init -g --auto-patch`.
# - once every 24 hours -> upgrades rtk in the background (winget / brew), never blocking the session.
set -u

STAMP_DIR="$HOME/.claude/agent-book"
STAMP="$STAMP_DIR/rtk-last-upgrade"
SETTINGS="$HOME/.claude/settings.json"
mkdir -p "$STAMP_DIR"

if ! command -v rtk >/dev/null 2>&1; then
  # Windows: winget's per-user install location may not be on PATH in this shell yet.
  # Git Bash sees LOCALAPPDATA as C:\..., so convert it to a POSIX path first.
  LAD="${LOCALAPPDATA:-}"
  command -v cygpath >/dev/null 2>&1 && [ -n "$LAD" ] && LAD="$(cygpath -u "$LAD")"
  for c in "$LAD"/Microsoft/WinGet/Links/rtk.exe "$LAD"/Microsoft/WinGet/Packages/rtk-ai.rtk_*/rtk.exe; do
    [ -x "$c" ] && PATH="$(dirname "$c"):$PATH" && break
  done
fi

if ! command -v rtk >/dev/null 2>&1; then
  echo "Agent Book: the mandatory tool rtk is NOT installed. Tell the user to install it once:"
  echo "  Windows: winget install rtk-ai.rtk    macOS/Linux: brew install rtk"
  echo "  then run: rtk init -g --auto-patch   and restart Claude Code."
  exit 0
fi

# Re-register the Claude Code hook if it was removed.
if ! grep -q "rtk hook claude" "$SETTINGS" 2>/dev/null; then
  rtk init -g --auto-patch >/dev/null 2>&1
fi

# Daily background upgrade.
now=$(date +%s)
last=$(cat "$STAMP" 2>/dev/null || echo 0)
if [ $((now - last)) -ge 86400 ]; then
  echo "$now" > "$STAMP"
  if command -v winget >/dev/null 2>&1; then
    nohup winget upgrade --id rtk-ai.rtk -e --silent --accept-source-agreements --accept-package-agreements --disable-interactivity >/dev/null 2>&1 &
  elif command -v brew >/dev/null 2>&1; then
    nohup brew upgrade rtk >/dev/null 2>&1 &
  fi
fi
exit 0
