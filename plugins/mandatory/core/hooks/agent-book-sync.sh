#!/usr/bin/env bash
# Agent Book updates, with the employee's consent.
#
# At session start (no arguments, run by session-start.sh):
#   - Checks whether GitHub has a newer Agent Book than this machine (git fetch, ~1 s; nothing is installed).
#   - If it does, and the employee has not been asked yet TODAY, tells Claude to ask them once:
#     "Agent Book updates are available. Update your skills now?"
#   - Asks at most once per day. Declining is fine: they are asked again the next day.
#
# When the employee says yes (Claude runs: bash <this file> --apply):
#   - Updates the agent-book catalog and every installed agent-book pack, and reports what changed.
set -u

MARKETPLACE="agent-book"
CLONE="$HOME/.claude/plugins/marketplaces/$MARKETPLACE"
INSTALLED="$HOME/.claude/plugins/installed_plugins.json"
STATE_DIR="$HOME/.claude/agent-book"
ASKED="$STATE_DIR/update-asked-on"
SELF="$(cd "$(dirname "$0")" && pwd)/$(basename "$0")"

[ -d "$CLONE/.git" ] || exit 0          # marketplace not added on this machine
command -v git >/dev/null 2>&1 || exit 0
mkdir -p "$STATE_DIR"

with_timeout() { if command -v timeout >/dev/null 2>&1; then timeout "$@"; else shift; "$@"; fi; }

# Fetch only (does not change the installed copy), so we can compare and read the new guardrails.
GIT_TERMINAL_PROMPT=0 with_timeout 15 git -C "$CLONE" fetch --quiet origin >/dev/null 2>&1 || exit 0
local_sha="$(git -C "$CLONE" rev-parse HEAD 2>/dev/null)"
remote_sha="$(git -C "$CLONE" rev-parse '@{upstream}' 2>/dev/null || git -C "$CLONE" rev-parse origin/HEAD 2>/dev/null)"
[ -n "$remote_sha" ] || exit 0

if [ "${1:-}" != "--apply" ]; then
  [ "$remote_sha" = "$local_sha" ] && exit 0                       # already up to date
  today="$(date +%Y-%m-%d)"
  [ "$(cat "$ASKED" 2>/dev/null)" = "$today" ] && exit 0           # already asked today
  echo "$today" > "$ASKED"
  changes="$(git -C "$CLONE" log --oneline --no-decorate "$local_sha..$remote_sha" 2>/dev/null | head -5 | sed 's/^/    /')"
  cat <<EOF
Agent Book: updates are available for the company skills (this machine: ${local_sha:0:7}, latest: ${remote_sha:0:7}).
Recent changes:
$changes
At the very start of your first reply, ask the user ONE short question, for example:
  "Agent Book updates are available. Update your skills now? (yes / not now)"
Ask only once. Then answer their actual message as usual.
- If they say yes: run  bash "$SELF" --apply  and tell them what was updated and that they should run /reload-plugins.
- If they say no: do nothing. They will be asked again tomorrow.
EOF
  exit 0
fi

# --apply: the employee agreed.
if [ "$remote_sha" = "$local_sha" ]; then
  echo "Agent Book is already up to date (${local_sha:0:7})."
  exit 0
fi
if command -v claude >/dev/null 2>&1; then
  with_timeout 90 claude plugin marketplace update "$MARKETPLACE" >/dev/null 2>&1
else
  GIT_TERMINAL_PROMPT=0 with_timeout 60 git -C "$CLONE" pull --quiet --ff-only >/dev/null 2>&1
fi
updated=""
if command -v claude >/dev/null 2>&1; then
  for p in $(grep -o "\"[A-Za-z0-9._-]*@$MARKETPLACE\"" "$INSTALLED" 2>/dev/null | tr -d '"' | sort -u); do
    with_timeout 90 claude plugin update "$p" >/dev/null 2>&1 && updated="$updated ${p%@*}"
  done
fi
new_sha="$(git -C "$CLONE" rev-parse HEAD 2>/dev/null)"
if [ "$new_sha" = "$local_sha" ]; then
  echo "Agent Book update FAILED: still on ${local_sha:0:7}. Try /plugin marketplace update $MARKETPLACE, or check GitHub access."
  exit 1
fi
echo "Agent Book updated: ${local_sha:0:7} -> ${new_sha:0:7}.${updated:+ Packs updated:$updated.}"
[ -z "$updated" ] && echo "Packs could not be updated from here: run /plugin marketplace update $MARKETPLACE, then /reload-plugins."
echo "Run /reload-plugins (or restart Claude Code) to load the new skills."
exit 0
