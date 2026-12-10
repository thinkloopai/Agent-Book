#!/usr/bin/env python3
"""Scan every pack in the Agent Book with NVIDIA SkillSpector.

Scans each pack listed in .claude-plugin/marketplace.json, local and third-party (GitHub) alike.
Each part is scanned on its own so accepted findings can be baselined per part:
  - skills/<name>/              each skill folder
  - hooks/                      as one unit
  - agents/*.md, commands/*.md  file by file

Accepted risks: when the repo owner accepts a pack's HIGH/CRITICAL findings, run with --write-baselines.
That stores them in security/baselines/<pack>/. Later scans suppress exactly those findings, so a new
version of the pack passes only if it adds NO new risky findings.

Third-party packs must be pinned to a commit (`sha`); scripts/update_pins.py moves the pin automatically.

Exit code: 0 = all clean, 1 = HIGH/CRITICAL risk (or an unpinned third-party pack), 2 = error.

Usage:
  python scripts/scan_all.py                          # scan everything (static, no LLM key needed)
  python scripts/scan_all.py --only caveman           # scan one pack
  python scripts/scan_all.py --only caveman --write-baselines   # owner accepts current findings
  python scripts/scan_all.py --llm                    # add the semantic stage (needs SKILLSPECTOR_PROVIDER)
"""
import argparse
import json
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MARKETPLACE = ROOT / ".claude-plugin" / "marketplace.json"
BASELINES = ROOT / "security" / "baselines"
REPORTS = ROOT / "reports"


def skillspector() -> str:
    exe = shutil.which("skillspector") or shutil.which(str(Path.home() / ".local" / "bin" / "skillspector"))
    if not exe:
        sys.exit("SkillSpector is not installed. Install it with:\n"
                 "  python -m pip install git+https://github.com/NVIDIA/skillspector.git")
    return exe


def load_plugins() -> list:
    return json.loads(MARKETPLACE.read_text(encoding="utf-8"))["plugins"]


def source_url(src: dict) -> str:
    """Git URL of a third-party source (`github` or `git-subdir`)."""
    kind = src.get("source")
    if kind == "github":
        return f"https://github.com/{src['repo']}.git"
    if kind in ("git-subdir", "url", "git"):
        return src["url"]
    raise ValueError(f"Unsupported source type: {kind}")


def fetch(plugin: dict, tmp: Path, sha: str | None = None) -> Path:
    """Return the pack's folder: local path, or the repo checked out at `sha` (default: pinned sha)."""
    src = plugin["source"]
    if isinstance(src, str):
        return (ROOT / src).resolve()
    url = source_url(src)
    sha = sha or src.get("sha")
    dest = tmp / f"{plugin['name']}-{(sha or 'head')[:12]}"
    if sha:
        git = ["git", "-C", str(dest)]
        dest.mkdir(parents=True)
        subprocess.run(git + ["init", "--quiet"], check=True)
        subprocess.run(git + ["fetch", "--quiet", "--depth", "1", url, sha], check=True)
        subprocess.run(git + ["checkout", "--quiet", "FETCH_HEAD"], check=True)
    else:
        subprocess.run(["git", "clone", "--depth", "1", "--quiet", url, str(dest)], check=True)
    return dest / src.get("path", "")


def _paths(pack: Path, manifest: dict, key: str, default: str) -> list:
    """Folders/files a plugin declares for `key` in plugin.json (string or list), plus the default folder."""
    val = manifest.get(key)
    vals = [val] if isinstance(val, str) else list(val or []) if isinstance(val, list) else []
    out = [(pack / v).resolve() for v in vals if isinstance(v, str)]
    out.append((pack / default).resolve())
    seen, uniq = set(), []
    for o in out:
        if o not in seen and o.exists():
            seen.add(o)
            uniq.append(o)
    return uniq


def targets(pack: Path):
    """Yield (label, path) for every part of a pack that gets scanned.

    Reads .claude-plugin/plugin.json so custom component paths (e.g. "skills": "./.claude/skills/")
    are scanned too. A pack that is itself a single skill (SKILL.md at its root, e.g. a git-subdir pack)
    is scanned as one skill.
    """
    manifest = {}
    mf = pack / ".claude-plugin" / "plugin.json"
    if mf.is_file():
        try:
            manifest = json.loads(mf.read_text(encoding="utf-8"))
        except json.JSONDecodeError:
            manifest = {}
    if (pack / "SKILL.md").is_file():
        yield f"skills__{pack.name}", pack
    for base in _paths(pack, manifest, "skills", "skills"):
        if (base / "SKILL.md").is_file() and base != pack:
            yield f"skills__{base.name}", base
            continue
        if base.is_dir():
            for d in sorted(p for p in base.iterdir() if (p / "SKILL.md").is_file()):
                yield f"skills__{d.name}", d
    hooks = manifest.get("hooks")
    hook_paths = _paths(pack, manifest, "hooks", "hooks") if isinstance(hooks, (str, list)) else \
        [p for p in [(pack / "hooks").resolve()] if p.is_dir()]
    for h in hook_paths:
        if h.is_file() or any(h.iterdir()):
            yield ("hooks" if h.name == "hooks" else f"hooks__{h.name}"), h
    for sub in ("agents", "commands"):
        for base in _paths(pack, manifest, sub, sub):
            files = [base] if base.is_file() else sorted(base.glob("*.md"))
            for md in files:
                yield f"{sub}__{md.name}", md
    mcp = pack / ".mcp.json"
    if mcp.is_file():
        yield "mcp", mcp


def scan_pack(plugin: dict, pack: Path, exe: str, llm: bool = False, write_baselines: bool = False) -> list:
    """Scan one pack. Returns [(label, status, code)], code 0 pass / 1 risky / 2 error."""
    name = plugin["name"]
    results = []
    for label, path in targets(pack):
        baseline = BASELINES / name / f"{label}.json"
        if write_baselines:
            res = subprocess.run([exe, "baseline", str(path), "-o", "-", "--reason",
                                  "Accepted by the Agent Book owner"] + ([] if llm else ["--no-llm"]),
                                 capture_output=True, text=True, encoding="utf-8")
            if res.returncode == 0:
                baseline.parent.mkdir(parents=True, exist_ok=True)
                baseline.write_text(res.stdout, encoding="utf-8")
        cmd = [exe, "scan", str(path), "--format", "json"] + ([] if llm else ["--no-llm"])
        if baseline.exists():
            cmd += ["--baseline", str(baseline)]
        # stdout is captured instead of --output (SkillSpector's --output fails on Windows)
        res = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8")
        REPORTS.mkdir(exist_ok=True)
        (REPORTS / f"{name}__{label}.json").write_text(res.stdout, encoding="utf-8")
        code = res.returncode if res.returncode in (0, 1) else 2
        status = {0: "PASS" + (" (accepted findings baselined)" if baseline.exists() else ""),
                  1: "FAIL (new high/critical risk)" if baseline.exists() else "FAIL (high/critical risk)",
                  2: "ERROR"}[code]
        if code:
            print(f"\n--- {name} / {label}: {status} ---\n{res.stderr.strip()[-2000:]}")
        results.append((label, status, code))
    if not results:
        print(f"\n--- {name}: ERROR, nothing to scan (no skills, agents, commands, hooks or connectors found) ---")
        results.append(("(nothing found)", "ERROR (nothing scanned)", 2))
    return results


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--llm", action="store_true", help="also run the semantic (LLM) stage")
    ap.add_argument("--only", help="scan only this pack name")
    ap.add_argument("--write-baselines", action="store_true",
                    help="record the current findings as accepted (owner decision; use with --only)")
    args = ap.parse_args()
    if args.write_baselines and not args.only:
        sys.exit("--write-baselines needs --only <pack>: accept risks one pack at a time.")

    exe = skillspector()
    worst, rows = 0, []
    with tempfile.TemporaryDirectory() as tmp:
        for plugin in load_plugins():
            if args.only and plugin["name"] != args.only:
                continue
            src = plugin["source"]
            if isinstance(src, dict) and not src.get("sha"):
                rows.append((plugin["name"], "-", "FAIL (third-party not pinned to a sha)"))
                worst = max(worst, 1)
                continue
            for label, status, code in scan_pack(plugin, fetch(plugin, Path(tmp)), exe,
                                                  args.llm, args.write_baselines):
                rows.append((plugin["name"], label, status))
                worst = max(worst, code)

    print("\nSkillSpector results")
    for name, label, status in rows:
        print(f"  {status:<40} {name} / {label}")
    print(f"\nReports written to {REPORTS}")
    if not rows:
        print("Nothing was scanned.")
        return 2
    return worst


if __name__ == "__main__":
    sys.exit(main())
