#!/usr/bin/env python3
"""Keep third-party packs up to date, safely.

For every GitHub-sourced pack in .claude-plugin/marketplace.json:
  1. Look up the latest commit on its default branch.
  2. If it is newer than the pinned `sha`, scan that commit with SkillSpector
     (accepted findings in security/baselines/ stay suppressed; only NEW risk fails).
  3. Pass  -> move the pin to the new commit. Employees receive it through marketplace auto-update.
     Fail  -> keep the old pin and report it, so a person can review the new findings.

Run daily by .github/workflows/auto-update.yml. Exit 1 if any update was blocked.
"""
import json
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from scan_all import MARKETPLACE, fetch, scan_pack, skillspector, source_url  # noqa: E402


def latest_sha(url: str) -> str:
    out = subprocess.run(["git", "ls-remote", url, "HEAD"],
                         capture_output=True, text=True, check=True).stdout
    return out.split()[0]


def main() -> int:
    exe = skillspector()
    catalog = json.loads(MARKETPLACE.read_text(encoding="utf-8"))
    updated, blocked = [], []
    with tempfile.TemporaryDirectory() as tmp:
        for plugin in catalog["plugins"]:
            src = plugin["source"]
            if not isinstance(src, dict) or src.get("source") not in ("github", "git-subdir"):
                continue
            if plugin.get("autoUpdate") is False or "not-scanned" in plugin.get("tags", []):
                print(f"{plugin['name']}: held (findings not accepted by the owner), not auto-updated")
                continue
            new = latest_sha(source_url(src))
            if new == src.get("sha"):
                print(f"{plugin['name']}: up to date ({new[:7]})")
                continue
            print(f"{plugin['name']}: new commit {new[:7]} (pinned {str(src.get('sha'))[:7]}), scanning...")
            results = scan_pack(plugin, fetch(plugin, Path(tmp), sha=new), exe)
            # Any non-zero code blocks the update: 1 = new risk, 2 = scan error or nothing scanned.
            failed = [f"{label}: {status}" for label, status, code in results if code]
            if failed:
                blocked.append((plugin["name"], new, failed))
            else:
                src["sha"] = new
                updated.append((plugin["name"], new))

    if updated:
        MARKETPLACE.write_text(json.dumps(catalog, indent=2) + "\n", encoding="utf-8", newline="\n")
    print("\nUpdated:", ", ".join(f"{n} -> {s[:7]}" for n, s in updated) or "none")
    for name, sha, failed in blocked:
        print(f"BLOCKED: {name} {sha[:7]} has new HIGH/CRITICAL findings, so it stays on its current pin:")
        for f in failed:
            print(f"   - {f}")
    return 1 if blocked else 0


if __name__ == "__main__":
    sys.exit(main())
