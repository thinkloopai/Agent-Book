# Agent Book allow list

What employees may install, and where it comes from. Anything not on this list is not allowed.
Every item is installed at **user scope** (`~/.claude`), so it works in every project on the employee's machine.
Scan results and owner decisions are in [SCAN-LOG.md](SCAN-LOG.md).

---

## 1. Allowed

### Mandatory (installed for everyone)

| Pack | Source | What it gives | Scan |
|------|--------|---------------|------|
| `core` | `./plugins/mandatory/core` | `skill-advisor`, `meeting-notes`, company guardrails `CLAUDE.md` | Agent Book pack |
| `ponytail` | GitHub `DietrichGebert/ponytail` @ `ebd8654` | Lean code and task tracking | PASS |
| `caveman` | GitHub `JuliusBrussee/caveman` @ `41d4d9a` | Terse output, compression | CRITICAL, risk accepted by owner |
| `token-optimizer` | GitHub `alexgreensh/token-optimizer` @ `21c31fe` | Token and session monitoring | CRITICAL, risk and license accepted by owner |
| `open-code-review` | GitHub `alibaba/open-code-review` @ `814bc27`, `plugins/open-code-review/claude-code` | AI code review of Git diffs | PASS (SAFE, 0) |
| `graphify` | GitHub `Graphify-Labs/graphify` @ `c07e1e5` | Codebase knowledge graph, local MCP server via `uvx graphifyy==0.9.130` | CRITICAL, risk accepted by owner |
| `archify`, `archify-pr` | GitHub `tt-a1i/archify` @ `694919b`, `archify` and `archify-pr` | Architecture diagrams | CRITICAL / HIGH, risk accepted by owner |
| `rtk` (program) | `winget` / `brew` | Filters CLI output | Findings accepted by owner |

### Optional (installed by role)

| Pack | Role | Source | Skills and agents | Scan |
|------|------|--------|-------------------|------|
| `designer` | Designer | `./plugins/optional/designer` | `ui-review`, `brand-reference` (downloads one `DESIGN.md` from GitHub `voltagent/awesome-design-md` @ `dd50aa8`) | Agent Book pack; awesome-design-md findings accepted by owner |
| `ui-ux-pro-max` | Designer | GitHub `nextlevelbuilder/ui-ux-pro-max-skill` @ `16ee3db` | `ui-ux-pro-max`, `banner-design`, `brand`, `design`, `design-system`, `slides`, `ui-styling` | Added by owner decision; findings not yet accepted |
| `developer` | Developer | `./plugins/optional/developer` | `code-reviewer` agent, Context7 connector | Agent Book pack |
| Vercel skills (one pack per skill) | Developer | GitHub `vercel-labs/agent-skills` @ `5a37a63`, `skills/<name>` | `composition-patterns`, `deploy-to-vercel`, `react-best-practices`, `react-native-skills`, `react-view-transitions`, `vercel-optimize`, `writing-guidelines` | Findings accepted by owner |
| `tester` | Tester | `./plugins/optional/tester` | `test-plan` | Agent Book pack |
| `security` | Security | `./plugins/optional/security` | `security-reviewer` agent | Agent Book pack |
| `shannon` | Security | GitHub `KeygraphHQ/shannon` @ `ccd96a2`, `plugins/shannon` | Autonomous AI pentester (AGPL-3.0). Authorized targets only | CRITICAL, risk accepted by owner |

Note on `design`: its logo script sends `ATLASCLOUD_API_KEY`, `MUAPI_API_KEY` or `UBERLLM_API_KEY` to non-approved image APIs. Do not set those keys unless the providers are approved.

---

## 2. Pending scan: claude.ai account plugins

These come from the claude.ai account, not the Agent Book, so they cannot be scanned from a local copy. They stay pending until their source is scanned.

| Area | Plugins |
|------|---------|
| Engineering | `engineering`, `superpowers`, `plugin-dev`, `hookify`, `mcp-server-dev`, `claude-code-setup`, `claude-md-management`, `session-report`, `playground`, `playwright`, `supabase`, `claude-security`, `agent-data-readiness`, `cowork-plugin-management` |
| Design | `design`, `frontend-design`, `design-drift`, `canva`, `adobe-for-creativity`, `brand-voice` |
| Finance | `pitch-agent`, `investment-banking`, `equity-research`, `private-equity`, `fund-admin`, `kyc-screener`, `finance`, `claude-for-financial-advisors`, `receipts` |
| Legal | `legal`, `commercial-legal`, `corporate-legal`, `employment-legal`, `privacy-legal`, `product-legal`, `ip-legal`, `litigation-legal`, `regulatory-legal`, `ai-governance-legal`, `legal-clinic`, `law-student`, `legal-builder-hub` |
| Business | `sales`, `marketing`, `customer-support`, `product-management`, `human-resources`, `operations`, `small-business`, `productivity`, `enterprise-search`, `data` |
| Specialist | `bio-research`, `runway-api`, `unreal-engine-skills-for-claude-code`, `project-artifact`, `pdf-viewer`, `math-olympiad` |

---

## 3. Not allowed (duplicates)

| Item | Use instead |
|------|-------------|
| `design-taste-frontend` | `ui-ux-pro-max` |
| `vercel-cli-with-tokens` | `deploy-to-vercel` |
| `web-design-guidelines` | `design` account plugin (`accessibility-review`, `design-critique`) |
| `model-builder` | `pitch-agent` |
| `earnings-reviewer` | `equity-research` + `pitch-agent` |
| `month-end-closer`, `gl-reconciler`, `statement-auditor` | `fund-admin` |
| `valuation-reviewer` | `private-equity` |
| `market-researcher` | `equity-research` + `pitch-agent` |
| `operations` (KYC-only edition) | `kyc-screener` |
| `skill-creator` (standalone plugin) | Built-in `anthropic-skills:skill-creator` |
| Any copy installed outside the Agent Book (for example `token-optimizer@alexgreensh-token-optimizer`) | The `@agent-book` version |

---

## Changing this list

1. Scan the item (`skillspector scan <path> --no-llm`) and record the result in `SCAN-LOG.md`.
2. Add it to `.claude-plugin/marketplace.json`, both installers, the `skill-advisor` table and the README.
3. Move it to the right section here, in a pull request. Never commit straight to `main`.
