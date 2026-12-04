#!/usr/bin/env bash
# Sourced by rtk-maintain.sh and rtk-guard.sh: puts rtk on PATH if winget installed it
# somewhere this shell does not see yet (Windows). Afterwards `command -v rtk` tells if rtk exists.
if ! command -v rtk >/dev/null 2>&1; then
  # Git Bash sees LOCALAPPDATA as C:\..., so convert it to a POSIX path first.
  LAD="${LOCALAPPDATA:-}"
  command -v cygpath >/dev/null 2>&1 && [ -n "$LAD" ] && LAD="$(cygpath -u "$LAD")"
  for c in "$LAD"/Microsoft/WinGet/Links/rtk.exe "$LAD"/Microsoft/WinGet/Packages/rtk-ai.rtk_*/rtk.exe; do
    [ -x "$c" ] && PATH="$(dirname "$c"):$PATH" && break
  done
fi
