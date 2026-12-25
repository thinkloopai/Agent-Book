#!/usr/bin/env bash
# Agent Book installer (macOS / Linux)
# Usage:
#   bash install.sh                     (asks which roles)
#   bash install.sh developer tester
set -euo pipefail

# ---- Edit these when you add packs (keep in sync with .claude-plugin/marketplace.json) ----
REPO="thinkloopai/Agent-Book"
MARKETPLACE="agent-book"
MANDATORY=(core ponytail caveman token-optimizer open-code-review graphify archify archify-pr)
# Mandatory tools (programs, not plugins) are installed below: rtk
OPTIONAL=(designer developer tester security)
DEVELOPER_SKILLS=(composition-patterns deploy-to-vercel react-best-practices react-native-skills react-view-transitions vercel-optimize writing-guidelines)   # third-party, one plugin per skill
OPTIONAL_DESC=("UI review, UI UX Pro Max, accessibility, design handoff" \
               "Code review, library docs connector, React / Vercel skills" \
               "Test plans, bug reports" \
               "Secure code review, authorized pen testing")
# -------------------------------------------------------------------------------------------

if ! command -v claude >/dev/null 2>&1; then
  echo "Claude Code is not installed. Install it first: https://claude.com/claude-code"
  exit 1
fi

echo "Adding the company Agent Book ($REPO)..."
claude plugin marketplace add "$REPO"
claude plugin marketplace update "$MARKETPLACE"

# Updates are offered, not forced: the core pack asks the employee once a day ("Update your skills now?").
# Background auto-update is therefore turned OFF, so nothing updates without their yes.
SETTINGS="$HOME/.claude/settings.json"
[ -f "$SETTINGS" ] && cp "$SETTINGS" "$SETTINGS.bak-agent-book"
MERGE='const fs=require("fs"),[f,repo,name]=process.argv.slice(1);let s={};try{s=JSON.parse(fs.readFileSync(f,"utf8"))}catch(e){}
s.extraKnownMarketplaces=s.extraKnownMarketplaces||{};s.extraKnownMarketplaces[name]={source:{source:"github",repo},autoUpdate:false};
fs.writeFileSync(f,JSON.stringify(s,null,2)+"\n")'
if command -v node >/dev/null 2>&1; then
  node -e "$MERGE" "$SETTINGS" "$REPO" "$MARKETPLACE" && echo "Updates for $MARKETPLACE will be offered once a day."
else
  echo "Node.js not found: leave auto-update off for $MARKETPLACE (/plugin > Marketplaces); updates are offered once a day."
fi

# Mandatory packs: user scope = active in every project on this machine.
echo; echo "Installing MANDATORY packs (all projects)..."
for p in "${MANDATORY[@]}"; do claude plugin install "$p@$MARKETPLACE" --scope user; done

# Company guardrails: ~/.claude/agent-book/CLAUDE.md, imported by ~/.claude/CLAUDE.md (applies to every project).
# The core pack refreshes this file at the start of every session, so it stays up to date.
echo; echo "Installing company guardrails (CLAUDE.md for all projects)..."
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
if [ -f "$SCRIPT_DIR/plugins/mandatory/core/guardrails/CLAUDE.md" ]; then
  AGENT_BOOK_QUIET=1 CLAUDE_PLUGIN_ROOT="$SCRIPT_DIR/plugins/mandatory/core" bash "$SCRIPT_DIR/plugins/mandatory/core/hooks/sync-guardrails.sh"
else
  echo "Guardrails file not found next to this script; the core pack will add it on the next session."
fi

# Mandatory tools (programs, not plugins)
echo; echo "Installing MANDATORY tools..."
# rtk: CLI proxy that filters command output before Claude reads it (saves tokens). https://github.com/rtk-ai/rtk
if ! command -v rtk >/dev/null 2>&1; then
  if command -v brew >/dev/null 2>&1; then brew install rtk
  else echo "Homebrew not found. Install rtk yourself (https://github.com/rtk-ai/rtk), then run: rtk init -g"; fi
fi
command -v rtk >/dev/null 2>&1 && rtk init -g --auto-patch

if ! command -v skillspector >/dev/null 2>&1; then
  echo; echo "NVIDIA SkillSpector is not installed. It is required before installing any outside skill or plugin:"
  echo "  python -m pip install git+https://github.com/NVIDIA/skillspector.git"
fi

# Optional packs: chosen by role.
ROLES=("$@")
if [ ${#ROLES[@]} -eq 0 ]; then
  echo; echo "OPTIONAL role packs:"
  for i in "${!OPTIONAL[@]}"; do printf "  %d) %-10s %s\n" $((i+1)) "${OPTIONAL[$i]}" "${OPTIONAL_DESC[$i]}"; done
  read -r -p "Pick numbers separated by commas (e.g. 2,3), 'all', or press Enter to skip: " answer
  if [ "$answer" = "all" ]; then
    ROLES=("${OPTIONAL[@]}")
  elif [ -n "$answer" ]; then
    IFS=',' read -ra picks <<< "$answer"
    for n in "${picks[@]}"; do ROLES+=("${OPTIONAL[$(( ${n// /} - 1 ))]}"); done
  fi
fi

for r in "${ROLES[@]+"${ROLES[@]}"}"; do
  if [[ " ${OPTIONAL[*]} " == *" $r "* ]]; then
    claude plugin install "$r@$MARKETPLACE" --scope user
    # Third-party packs that belong to a role
    case "$r" in
      designer)  claude plugin install "ui-ux-pro-max@$MARKETPLACE" --scope user ;;
      security)  claude plugin install "shannon@$MARKETPLACE" --scope user ;;
      developer) for s in "${DEVELOPER_SKILLS[@]}"; do claude plugin install "$s@$MARKETPLACE" --scope user; done ;;
    esac
  else
    echo "Unknown role '$r', skipped."
  fi
done

echo; echo "Done. Restart Claude Code. Add more role packs any time with /plugin install <role>@$MARKETPLACE"
