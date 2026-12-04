#!/usr/bin/env bash
# PreToolUse hook (core pack) for the Bash and PowerShell tools.
# rtk is required to run commands. If rtk is missing, the command is BLOCKED (exit 2) and Claude is told
# to ask the user to install rtk. Commands that install or set up rtk itself are allowed through.
# When rtk is present this hook does nothing: rtk's own hook (`rtk hook claude` in settings.json) rewrites the command.
input=$(cat)
. "$(dirname "$0")/find-rtk.sh"
command -v rtk >/dev/null 2>&1 && exit 0

if printf '%s' "$input" | grep -Eq 'rtk-ai\.rtk|brew (install|upgrade) rtk|rtk init|rtk --version'; then
  exit 0
fi

cat >&2 <<'EOF'
BLOCKED by the Agent Book: rtk is required to run commands, and it is not installed on this machine.
Stop and tell the user: "rtk is not installed. I need rtk to run commands. Please enable it:"
  Windows:     winget install rtk-ai.rtk
  macOS/Linux: brew install rtk
  then:        rtk init -g --auto-patch   and restart Claude Code.
Do not run any other command until rtk is installed. With the user's yes, you may run the install commands above.
EOF
exit 2
