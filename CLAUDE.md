# Agent Book: rules for working in this repo

This repo is the company's central library of Claude Code packs (skills, agents, commands, connectors, hooks).
Anything merged here reaches every employee, so it is treated like production code.

## Rule 1: scan before adding. No exceptions.

Before adding or changing ANY skill, agent, command, connector, hook or third-party plugin:

1. Scan it with **NVIDIA SkillSpector**:
   - Use the `skill-inspector` skill if it is available, **or**
   - Run `skillspector scan <path> --no-llm` (add `--recursive` for a folder of skills), **or**
   - Run `python scripts/scan_all.py --only <pack>` for a whole pack.
2. **HIGH or CRITICAL risk (exit code 1): do not add it.** Report the findings to the user and stop.
   Only exception: the repo owner sees the findings and explicitly accepts the risk. Then record them as baselines
   (`python scripts/scan_all.py --only <pack> --write-baselines`), note it in `security/accepted-risks.json`,
   and record the decision in `SCAN-LOG.md`. Baselines suppress only those exact findings; anything new still fails.
3. **MEDIUM findings:** show them to the user and add it only if they explicitly accept each one.
4. If SkillSpector is not installed, stop and tell the user to install it:
   `python -m pip install git+https://github.com/NVIDIA/skillspector.git`
   Never skip the scan, and never treat a missing scanner as a pass.
5. Put the scan result (PASS / findings accepted) in the pull request description.

A clean scan is not proof of safety: still read every file you add.
The `SkillSpector scan` GitHub check re-scans every pack on each pull request.

## Rule 2: where things go

- **Mandatory** (every employee, every project): `plugins/mandatory/<pack>/`, `"category": "mandatory"`.
- **Optional** (picked by role): `plugins/optional/<role>/`, `"category": "optional"`.
- Roles: `designer`, `developer`, `tester`, `security`. A new role needs a new pack (see README).
- Third-party plugins are referenced by GitHub source in `.claude-plugin/marketplace.json`, never copied in,
  and always pinned to the last scanned commit with `sha`. The daily `auto-update.yml` job moves the pin after a passing scan;
  never move it by hand without scanning.
  Check their license before adding them.

When you add a pack, also update: `.claude-plugin/marketplace.json`, both installers (`install.ps1`, `install.sh`),
the `skill-advisor` table, and the README table.

## Rule 2b: never freeze versions

Do not add `version` fields to our packs or marketplace entries: commits drive updates, so every merged change
reaches employees automatically. Third-party updates flow through the daily scanned job; rtk upgrades itself daily.

## Rule 3: never commit

Secrets, API keys, tokens, customer data or personal data. Connectors read keys from environment variables.

## Employee guardrails

The guardrails every employee gets are below. They ship in the `core` pack and sync to each employee's machine.
Edit them only in `plugins/mandatory/core/guardrails/CLAUDE.md`.

@plugins/mandatory/core/guardrails/CLAUDE.md
