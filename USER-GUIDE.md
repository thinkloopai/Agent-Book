# Agent Book: Owner's Guide

How to set up, run and grow the company Agent Book: the central library of Claude Code skills, agents,
connectors and guardrails that every employee gets automatically.

**Contents**
1. [What the Agent Book is](#1-what-the-agent-book-is)
2. [One-time setup](#2-one-time-setup)
3. [Rolling it out to employees](#3-rolling-it-out-to-employees)
4. [How updates reach employees](#4-how-updates-reach-employees)
5. [Everyday tasks](#5-everyday-tasks)
6. [Security: the SkillSpector rule](#6-security-the-skillspector-rule)
7. [Watching it run](#7-watching-it-run)
8. [Troubleshooting](#8-troubleshooting)
9. [Where everything lives](#9-where-everything-lives)

---

## 1. What the Agent Book is

A private GitHub repo that works as a **Claude Code plugin marketplace**. Everything in it is a *pack*.

| Category | Meaning | Where it lives |
|----------|---------|----------------|
| **Mandatory** | Every employee gets it, in every project, automatically | `plugins/mandatory/` + third-party entries in the catalog |
| **Optional** | Employees choose packs for their role | `plugins/optional/<role>/` |

Packs are grouped by **role**, like the people you hire: `designer`, `developer`, `tester`, `security`.
New roles can be added any time.

**Mandatory today**

| Pack | What it does |
|------|--------------|
| `core` | Company guardrails `CLAUDE.md`, `skill-advisor` (suggests role packs), `meeting-notes`, and the session-start sync |
| `ponytail` | Token savings through leaner code and task tracking |
| `caveman` | Shorter, token-efficient responses (**accepted risk**) |
| `token-optimizer` | Token usage, cache-timeout and session monitoring (**accepted risk**; check the license) |
| `rtk` (program) | Filters command output before Claude reads it |

---

## 2. One-time setup

Do these once, in order.

1. **Replace placeholders.** The repo location is already set to `thinkloopai/Agent-Book`. Search the repo for `YOUR-COMPANY`
   (your company name) and replace them. They appear in the installers, README, guardrails and the catalog.
2. **GitHub repo.** The Agent Book lives in the **private** repo `thinkloopai/Agent-Book` (branch `main`).
3. **Branch protection** (Settings → Branches → rule for `main`):
   - Require a pull request before merging.
   - Require the status check **`SkillSpector scan / scan`**, so a failing scan blocks the merge.
   - Allow **`github-actions[bot]`** to push to `main`, so the daily auto-update job can commit new versions.
4. **Give employees read access** to the repo (an org team with Read is easiest). Claude Code downloads the
   Agent Book with their own git credentials.
5. **Optional, recommended: managed settings.** If your company manages Claude Code settings centrally, add the
   snippet from the README's *Updates* section. It enables the mandatory packs for everyone, even people who never
   run the installer, and keeps silent auto-update off so the daily "update your skills?" question stays in charge.

---

## 3. Rolling it out to employees

Send each employee these steps:

1. Install Claude Code, and sign in to GitHub (`gh auth login`).
2. Clone the Agent Book repo.
3. Run the installer from the repo folder:
   - **Windows:** `powershell -ExecutionPolicy Bypass -File install.ps1`
   - **macOS / Linux:** `bash install.sh`
4. Pick their role packs when asked (or skip; `skill-advisor` suggests them later).
5. Restart Claude Code.

**What the installer does**
- Adds the Agent Book with silent auto-update **off**: updates are offered once a day and need the employee's yes.
- Installs every **mandatory** pack at user scope, so it is active in every project.
- Installs the **guardrails** `CLAUDE.md` for all projects (`~/.claude/agent-book/CLAUDE.md`, imported from `~/.claude/CLAUDE.md`).
- Installs **rtk** (winget / brew) and hooks it into Claude Code.
- Warns if **NVIDIA SkillSpector** is missing (needed before installing any outside skill).

Employees run it **once**. After that, everything updates by itself.

---

## 4. How updates reach employees

**A change you merge is offered to every employee in their next Claude Code session, and installed when they say yes.**

```
You merge a change ──► GitHub (main)
                          │
     Employee opens Claude Code (next session)
                          │
     core's session-start check: "is GitHub newer than my copy?"  (~1 second, installs nothing)
                          │ yes
     ├─ guardrails: applied immediately, in this session (company rules never wait)
     └─ skills: Claude asks ONCE per day, at the start of its first reply:
           "Agent Book updates are available. Update your skills now? (yes / not now)"
              ├─ yes     → updates the catalog and every installed pack, then: run /reload-plugins
              └─ not now → nothing changes; asked again tomorrow
```

| What changed | When the employee has it |
|--------------|--------------------------|
| Guardrails (`CLAUDE.md`) | **Immediately**, at the start of their next session (no question asked) |
| Skills, agents, commands, connectors | **Offered** at the start of their next session (once a day). Installed when they say yes; active after `/reload-plugins` |
| Third-party plugins (ponytail, caveman, token-optimizer) | The daily job adopts new upstream versions after a passing scan; then as above |
| rtk | Upgraded to the latest release once a day on each machine |

- **Asked once a day at most.** If they say "not now", they are asked again the next day, never twice in one day.
- **Silent background updates are off** (`autoUpdate: false`), so skills never change without the employee's yes.
- **Self-repair:** if rtk's hook or the guardrails import is removed, the next session puts it back.
- **Update by hand any time:** `/plugin marketplace update agent-book`, then `/reload-plugins`.

**Nothing is frozen.** Our packs have no `version` numbers (every commit is a new version), so you never need to bump anything.

> If an employee is offline or loses repo access, the check is skipped silently and they keep their current
> version until it can reach GitHub again.

---

## 5. Everyday tasks

Ask Claude Code to do these inside the Agent Book repo; its `CLAUDE.md` makes it follow the rules (scan first, update the lists).

### Add a skill or agent to a role
1. Ask Claude: *"Add a skill that does X to the developer pack."*
2. Claude writes it under `plugins/optional/developer/skills/<name>/SKILL.md` and scans it with SkillSpector.
3. Open a pull request. When the scan check passes, merge. Everyone with that role is offered it in their next session.

### Make something mandatory for everyone
Put it in `plugins/mandatory/core/` (or a new pack under `plugins/mandatory/`), or ask Claude to.

### Add a third-party plugin
Ask Claude: *"Add <github-url> as a mandatory/optional pack."* Claude will:
1. Research it (what it is, license, what it installs).
2. **Scan it with SkillSpector.** HIGH/CRITICAL means it stops and shows you the findings.
3. Add it to the catalog, pinned to the scanned commit. The daily job keeps it updated from then on.

### Accept a risky plugin anyway
If you decide to accept findings (as you did for caveman and token-optimizer), say so explicitly. Claude records the
findings as **baselines** (`security/baselines/<pack>/`), logs the decision in `SCAN-LOG.md` and
`security/accepted-risks.json`. From then on only **new** findings block updates.

### Add a new role (e.g. data analyst)
Ask Claude: *"Create a data-analyst role pack."* It copies a role folder, registers it in the catalog, both
installers and the `skill-advisor` table.

### Change the guardrails
Edit `plugins/mandatory/core/guardrails/CLAUDE.md` (only there), open a PR, merge. Applied for everyone at their next session.

### Remove a pack
Ask Claude to remove it from the catalog and both installers. Employees stop receiving updates for it; to remove
it from machines, tell them to run `/plugin uninstall <pack>@agent-book` (or remove it from managed settings).

---

## 6. Security: the SkillSpector rule

Nothing enters the Agent Book without an **NVIDIA SkillSpector** scan. It is enforced in four places:

| Layer | What happens |
|-------|--------------|
| Repo `CLAUDE.md` | Claude must scan before adding anything, and stops on HIGH/CRITICAL |
| Pull request check | `SkillSpector scan` re-scans **every** pack on each PR and blocks merges on HIGH/CRITICAL |
| Daily auto-update job | New upstream versions are scanned first and adopted only if they add no new HIGH/CRITICAL findings |
| Employee guardrails | Employees must scan any outside skill or plugin before installing it |

**Results of the current scan** are in [SCAN-LOG.md](SCAN-LOG.md).
- `ponytail`: passed.
- `caveman` and `token-optimizer`: CRITICAL; you accepted the risk.
- `rtk`: you accepted its findings; it's a program, so SkillSpector can't scan the program itself.

**Guardrails that limit the accepted risks** (in the employee `CLAUDE.md`): never run `caveman-compress` on files
with secrets or customer data, and no caveman sign-in, Auto routing or telemetry without approval.

> A clean scan reduces risk; it does not prove safety. Keep reviewing what you add.

**License reminder:** `token-optimizer` is PolyForm-Noncommercial. Confirm your company may use it (or get a commercial license).

---

## 7. Watching it run

In GitHub → **Actions**:

| Workflow | When | If it fails |
|----------|------|-------------|
| **SkillSpector scan** | Every PR and push to `main` | Open the run, read the findings, fix or remove the pack. Don't merge |
| **Auto-update third-party packs** | Daily, 03:00 UTC (or run it by hand: *Run workflow*) | A new upstream version added new HIGH/CRITICAL findings. It stays on the previous version. Review the findings in the run's report artifact: accept (baseline it) or leave it |

Turn on GitHub notifications for failed workflow runs so you hear about blocked updates.

**Run a scan yourself:** `python scripts/scan_all.py` (all packs) or `python scripts/scan_all.py --only <pack>`.
**Check for updates now:** `python scripts/update_pins.py`, or run the auto-update workflow by hand.

---

## 8. Troubleshooting

| Problem | Fix |
|---------|-----|
| An employee doesn't have a change | Ask them to start a new session, or run `/plugin marketplace update agent-book` then `/reload-plugins`. Check they still have repo access |
| Installer says Claude Code is not installed | Install Claude Code first so the `claude` command works in a terminal, then re-run |
| "rtk is NOT installed" in a session | `winget install rtk-ai.rtk` (Windows) or `brew install rtk`, then `rtk init -g --auto-patch` and restart |
| Daily job can't push | Allow `github-actions[bot]` to push to `main` in branch protection |
| SkillSpector errors on Windows with `--output` | Known SkillSpector bug; the scripts already capture output instead |
| An employee's personal settings were changed | The installer backs up `~/.claude/settings.json` to `settings.json.bak-agent-book` first |

---

## 9. Where everything lives

| Path | What it is |
|------|------------|
| `.claude-plugin/marketplace.json` | The catalog: every pack, mandatory/optional, role tags, third-party pins |
| `plugins/mandatory/core/` | Core pack: guardrails, skills, session-start hooks |
| `plugins/mandatory/core/guardrails/CLAUDE.md` | **The employee guardrails** (edit here only) |
| `plugins/mandatory/core/hooks/` | `session-start.sh` → `agent-book-sync.sh`, `sync-guardrails.sh`, `rtk-maintain.sh` |
| `plugins/optional/<role>/` | Role packs |
| `install.ps1`, `install.sh` | Employee installers |
| `CLAUDE.md` | Rules for anyone (or Claude) working on this repo |
| `scripts/scan_all.py` | Scan every pack with SkillSpector |
| `scripts/update_pins.py` | Find, scan and adopt new third-party versions |
| `.github/workflows/` | `skillspector.yml` (PR check), `auto-update.yml` (daily updates) |
| `security/baselines/` | Accepted SkillSpector findings, per pack |
| `security/accepted-risks.json`, `SCAN-LOG.md` | Record of every scan and decision |
| `README.md` | Quick reference for employees and contributors |
