# Agent Book

> **Owner?** Start with the [Owner's Guide](USER-GUIDE.md): setup, rollout, updates, security and everyday tasks.

Our company's central library of Claude Code **skills, agents, commands and connectors**, organized like a team:
every pack is either **mandatory** or **optional**, and is grouped by **role**.

---

## How it is organized

### 1. Category: mandatory or optional

| Category | Who gets it | Where it is installed |
|----------|-------------|-----------------------|
| **Mandatory** | Every employee, always | **User scope** (`~/.claude`), so it is active in **every** Claude Code project on their machine automatically |
| **Optional** | Employees pick the role packs they need | User scope, only if chosen. The `skill-advisor` skill (mandatory) also suggests the right pack when someone starts a matching task |

### 2. Segregation: by role, like the people we hire

| Pack | Category | Role | What's inside |
|------|----------|------|---------------|
| `core` | Mandatory | Everyone | `skill-advisor`, `meeting-notes`, company guardrails `CLAUDE.md` (auto-synced) |
| `ponytail` | Mandatory | Everyone | Third-party: token optimization via leaner code, task tracking (MIT) |
| `caveman` | Mandatory | Everyone | Third-party: output-text token optimizer (Apache-2.0). **Accepted risk**, see [SCAN-LOG.md](SCAN-LOG.md) |
| `token-optimizer` | Mandatory | Everyone | Third-party: token usage, cache timeout and session monitoring (PolyForm-Noncommercial, check license). **Accepted risk** |
| `rtk` (tool) | Mandatory | Everyone | Third-party program, not a plugin: filters CLI output before Claude reads it. Installed by the installers (`winget`/`brew`) + `rtk init -g --auto-patch` |
| `open-code-review` | Mandatory | Everyone | Third-party (alibaba, Apache-2.0): AI code review of Git diffs. SkillSpector SAFE |
| `graphify` | Mandatory | Everyone | Third-party (Graphify-Labs, Apache-2.0): knowledge graph of a codebase, runs a local MCP server via `uvx` (PyPI `graphifyy`). **Accepted risk** |
| `archify`, `archify-pr` | Mandatory | Everyone | Third-party (tt-a1i, Apache-2.0): architecture diagrams, and for pull requests. **Accepted risk** |
| `designer` | Optional | Designer | `ui-review` skill, `brand-reference` skill (fetches one brand's `DESIGN.md` from `voltagent/awesome-design-md`, pinned, findings accepted) |
| `ui-ux-pro-max` | Optional | Designer | Third-party (MIT): UI/UX design intelligence plus `banner-design`, `brand`, `design`, `design-system`, `slides`, `ui-styling`. Installed with the designer role. Added by owner decision; scanned afterwards, see [SCAN-LOG.md](SCAN-LOG.md) |
| `developer` | Optional | Developer | `code-reviewer` agent, Context7 library docs connector |
| Vercel skills (7 packs: `composition-patterns`, `deploy-to-vercel`, `react-best-practices`, `react-native-skills`, `react-view-transitions`, `vercel-optimize`, `writing-guidelines`) | Optional | Developer | Third-party (vercel-labs, MIT), one pack per skill: React, React Native, composition, view transitions, Vercel deploy/optimize, writing guidelines. Installed with the developer role. **Findings accepted**, see [SCAN-LOG.md](SCAN-LOG.md) |
| `tester` | Optional | Tester / QA | `test-plan` skill |
| `security` | Optional | Security / pen tester | `security-reviewer` agent |
| `shannon` | Optional | Security / pen tester | Third-party (KeygraphHQ, **AGPL-3.0**): autonomous white-box AI pentester. Only against systems the company owns or has written authorization to test. Installed with the security role. **Accepted risk** |

The full list of what employees may install, and what is not allowed, is in [ALLOWLIST.md](ALLOWLIST.md).

### Folder layout

```
agent-book/
├── .claude-plugin/marketplace.json       ← catalog: every pack, tagged mandatory/optional + role
├── install.ps1 / install.sh              ← employee installers
└── plugins/
    ├── mandatory/
    │   └── core/                         ← everyone, every project
    │       ├── .claude-plugin/plugin.json
    │       └── skills/  skill-advisor/  meeting-notes/
    └── optional/
        ├── designer/
        ├── developer/
        ├── tester/
        └── security/
```

Every pack (role) can hold any mix of:

| Folder / file | What it is |
|---------------|------------|
| `skills/<name>/SKILL.md` | Skills |
| `agents/<name>.md` | Subagents |
| `commands/<name>.md` | Slash commands |
| `.mcp.json` | Connectors (MCP servers) |
| `hooks/hooks.json` | Automations that run on events |

---

## For employees: install

**Windows**
```powershell
powershell -ExecutionPolicy Bypass -File install.ps1
```
**macOS / Linux**
```bash
bash install.sh
```

The script:
1. Adds the Agent Book.
2. Installs all **mandatory** packs at user scope (every project).
3. Shows the **optional** role packs and asks which ones you want.

Skip the question by naming roles: `install.ps1 -Roles developer,tester` or `bash install.sh developer tester`.

**From inside Claude Code instead**
```
/plugin marketplace add thinkloopai/Agent-Book
/plugin install core@agent-book
/plugin install ponytail@agent-book
/plugin install caveman@agent-book
/plugin install token-optimizer@agent-book
/plugin install developer@agent-book        ← any optional role
```

**Updates are offered once a day** (see [Updates](#updates)). To force one now: `/plugin marketplace update agent-book`.

> The repo is private: you need access to the `thinkloopai/Agent-Book` GitHub repo and must be signed in to git (`gh auth login`).

---

## Company guardrails (CLAUDE.md)

Every employee gets the same guardrails in **every** project:

1. The source is [`plugins/mandatory/core/guardrails/CLAUDE.md`](plugins/mandatory/core/guardrails/CLAUDE.md). Edit it only there.
2. The installer copies it to `~/.claude/agent-book/CLAUDE.md` and adds one import line to the employee's `~/.claude/CLAUDE.md`:
   `@~/.claude/agent-book/CLAUDE.md`. Nothing else in their file is touched.
3. The `core` pack runs a SessionStart hook ([`sync-guardrails.sh`](plugins/mandatory/core/hooks/sync-guardrails.sh)) that refreshes the file every session.
   To roll out new guardrails, just merge the change: employees get them at their next session, without being asked.

The repo's own root [`CLAUDE.md`](CLAUDE.md) holds the rules for people working **on** the Agent Book and imports the same guardrails.

---

## Updates

Nothing in the Agent Book is frozen. New versions are offered to employees, who approve them with one tap:

| What | How it updates |
|------|----------------|
| **Our own packs** (`core`, role packs, guardrails) | No fixed `version`: every merged commit is a new version. At the start of each session the `core` pack checks GitHub. If anything is newer, Claude asks **once a day**: *"Agent Book updates are available. Update your skills now?"* Yes updates every installed pack; not now asks again tomorrow. Silent `autoUpdate` is **off**, so nothing changes without a yes |
| **Third-party plugins** (ponytail, caveman, token-optimizer) | The [`Auto-update third-party packs`](.github/workflows/auto-update.yml) job runs daily: it finds each plugin's newest commit, **scans it with SkillSpector**, and moves the pin if there are no *new* HIGH/CRITICAL findings. Employees are then offered it. A version with new findings is held back and the job fails, so an admin can review it |
| **rtk** (program) | **Required to run commands.** Every Bash and PowerShell command goes through rtk; if rtk is missing, the `core` pack blocks shell commands and Claude asks the employee to install it. The session-start hook upgrades it to the latest release once a day (`winget upgrade` / `brew upgrade`) and re-registers its Claude Code hooks (Bash and PowerShell) if they go missing |
| **Guardrails `CLAUDE.md`** | Always the latest: refreshed at the start of every session and, if changed, applied in that same session. Not asked; company rules never wait |

**Admins: enable the mandatory packs for the whole company** (optional, instead of relying on the installer). Put this in Claude Code's managed settings:
```json
{
  "extraKnownMarketplaces": {
    "agent-book": {
      "source": { "source": "github", "repo": "thinkloopai/Agent-Book" },
      "autoUpdate": false
    }
  },
  "enabledPlugins": {
    "core@agent-book": true,
    "ponytail@agent-book": true,
    "caveman@agent-book": true,
    "token-optimizer@agent-book": true
  }
}
```
`autoUpdate: false` keeps updates ask-first; managed settings stop employees from switching silent updates on.

> **Admin step:** if `main` is branch-protected, allow `github-actions[bot]` to push to it, or the daily update job cannot commit.

---

## Security: every pack is scanned with NVIDIA SkillSpector

Nothing gets into the Agent Book without passing [NVIDIA SkillSpector](https://github.com/NVIDIA/skillspector).

| Where | How |
|-------|-----|
| Before adding (contributor / Claude) | `skill-inspector` skill, or `skillspector scan <path> --no-llm`, or `python scripts/scan_all.py --only <pack>`. The root `CLAUDE.md` makes Claude do this first |
| Every pull request | The [`SkillSpector scan`](.github/workflows/skillspector.yml) GitHub check scans **all** packs, including third-party ones, and fails on HIGH/CRITICAL risk |
| Employees installing outside skills | The guardrails require a SkillSpector scan first |

Install SkillSpector (Python 3.12 or 3.13):
```bash
python -m pip install git+https://github.com/NVIDIA/skillspector.git
```
Scan everything locally: `python scripts/scan_all.py` (add `--llm` for the deeper semantic stage once `SKILLSPECTOR_PROVIDER` is set). Reports go to `reports/`.

> **Admin step:** in GitHub, make `SkillSpector scan / scan` a **required status check** on `main` (Settings → Branches), so a failing scan blocks the merge.

---

## For contributors

**First, always:** scan what you are adding with SkillSpector (see above). HIGH/CRITICAL means it is not added.

**Add a skill or agent to an existing role:** drop the file into that pack's `skills/` or `agents/` folder, update the table above, and open a pull request. Do not add a `version` field: commits drive updates.

**Add a new role** (for example `data-analyst`):
1. Copy `plugins/optional/tester` to `plugins/optional/data-analyst` and edit its `plugin.json`.
2. Add an entry to `.claude-plugin/marketplace.json` with `"category": "optional"` and `"tags": ["optional", "data-analyst"]`.
3. Add it to the `$Optional` / `OPTIONAL` lists in **both** installers.
4. Add a row to the `skill-advisor` table in `plugins/mandatory/core/skills/skill-advisor/SKILL.md`.

**Make something mandatory:** put it in `plugins/mandatory/core`, or create a new pack under `plugins/mandatory/`. Mark it `"category": "mandatory"` and add it to the `$Mandatory` / `MANDATORY` lists in both installers.

**Add a third-party plugin** (like ponytail): add a marketplace entry with a GitHub source instead of copying its files:
```json
{ "name": "x", "source": { "source": "github", "repo": "owner/repo" }, "category": "optional", "tags": ["optional", "developer"] }
```

**Rules**
- Never put secrets, API keys or customer data in this repo. Connectors that need keys must read them from environment variables.
- Write a clear `description`, because Claude uses it to decide when to use a skill or agent.
- Check the license of any third-party plugin before adding it.

> Every scan and decision is recorded in [SCAN-LOG.md](SCAN-LOG.md).

**Accepted risks.** If the owner accepts a pack's HIGH/CRITICAL findings, record them as SkillSpector baselines:
`python scripts/scan_all.py --only <pack> --write-baselines` (stored in `security/baselines/<pack>/`), and note the decision in
[`security/accepted-risks.json`](security/accepted-risks.json) and [SCAN-LOG.md](SCAN-LOG.md). From then on only *new* findings fail,
so the daily job keeps updating that pack automatically as long as new versions add no new risk.

**Pins.** Each third-party plugin's `sha` in `marketplace.json` is the last commit that passed the scan. The daily job moves it forward; you don't edit it by hand.
