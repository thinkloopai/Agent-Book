#!/usr/bin/env bash
# Single SessionStart entry point for the core pack. Hooks registered side by side run in parallel,
# so the steps are chained here to run in order:
#   1. agent-book-sync.sh  - pull the latest Agent Book from GitHub (if newer)
#   2. sync-guardrails.sh  - install the (possibly new) guardrails; apply them now if they changed
#   3. rtk-maintain.sh     - keep rtk installed, hooked and upgraded daily
# Anything a step prints is added to the session context for Claude.
set -u
DIR="$(cd "$(dirname "$0")" && pwd)"
bash "$DIR/agent-book-sync.sh"
bash "$DIR/sync-guardrails.sh"
bash "$DIR/rtk-maintain.sh"
exit 0
