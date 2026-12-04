# SkillSpector scan log

Every third-party pack is scanned with NVIDIA SkillSpector before it is added. Static scan (`--no-llm`), SkillSpector v2.13.7.
Exit code 1 = HIGH/CRITICAL risk: not added without an explicit, recorded decision.
Accepted findings are stored as baselines in `security/baselines/`. New versions are scanned daily by the auto-update job
and adopted automatically only if they add no new HIGH/CRITICAL findings.

| Date | Pack | Commit | Result | Decision |
|------|------|--------|--------|----------|
| 2026-12-04 | ponytail | `ebd8654` | Skills SAFE (score 0); commands clean; hooks: 1 HIGH (`band/metrics.ts:93`), reviewed: `RegExp.exec`, not command execution, so false positive. Exit 0 on all parts | **Added** (mandatory). Pinned to `ebd8654` |
| 2026-12-04 | caveman | `41d4d9a` | Skills CRITICAL 100, `DO_NOT_INSTALL` (all from `caveman-compress`); agents 6 HIGH; hooks and commands clean | **Added** (mandatory), risk accepted by the owner. Pinned to `41d4d9a` |
| 2026-12-04 | token-optimizer | `21c31fe` | Skills CRITICAL 100, `DO_NOT_INSTALL`, 155 HIGH/CRITICAL, only 20% coverage; hooks 2 HIGH; commands 5 HIGH. License PolyForm-Noncommercial | **Added** (mandatory), risk and license accepted by the owner. Pinned to `21c31fe` |
| 2026-12-04 | rtk | `c089965` | Hooks: 25 HIGH (mostly test files and other-agent adapters); plugin clean. The `rtk` binary itself cannot be scanned by SkillSpector | **Added**, findings accepted by the owner (mandatory tool, installed by the installers) |
| 2026-12-04 | rtk | (program) | Not a plugin, so it cannot be pinned or scanned like the others | **Auto-upgrades daily** on employee machines (owner decision: always latest) |
| 2026-12-04 | `banner-design` (personal skill) | local copy | SAFE, score 0 | **Allowed** |
| 2026-12-04 | `slides` (personal skill) | local copy | SAFE, score 0 | **Allowed** |
| 2026-12-04 | `writing-guidelines` (personal skill) | local copy | SAFE, score 0 | **Allowed** |
| 2026-12-04 | `deploy-to-vercel` (personal skill) | local copy | SAFE, score 7; 1 MEDIUM (unpinned `npx vercel`) | **Allowed**, MEDIUM accepted by the owner |
| 2026-12-04 | `react-view-transitions` (personal skill) | local copy | SAFE, score 7; 1 MEDIUM (unpinned `npx skills`) | **Allowed**, MEDIUM accepted by the owner |
| 2026-12-04 | `composition-patterns` (personal skill) | local copy | SAFE, score 20; 1 HIGH (MP3, `README.md:28`), reviewed: the heading "State Management (HIGH)" is a priority label, so false positive | **Allowed** |
| 2026-12-04 | `design-system` (personal skill) | local copy | CAUTION, score 36; 7 MEDIUM (subprocess in validator and tests, no tool scope, unpinned `npx shadcn`) | **Allowed**, MEDIUMs accepted by the owner |
| 2026-12-04 | `ui-styling` (personal skill) | local copy | CAUTION, score 42; 20 MEDIUM (subprocess in `shadcn_add.py` and tests, no tool scope, unpinned `npx shadcn`) | **Allowed**, MEDIUMs accepted by the owner |
| 2026-12-04 | `react-native-skills` (personal skill) | local copy | CAUTION, score 46; 1 HIGH (AE1, reference not fully inspected); 4 MEDIUM (P4 behavior manipulation in guidance text, unpinned `npx expo`) | **Allowed**, findings accepted by the owner |
| 2026-12-04 | `react-best-practices` (personal skill) | local copy | DO NOT INSTALL, score 59, exit 1; 2 HIGH OH1 (`AGENTS.md:2537`, `rules/rendering-hydration-no-flicker.md:63`), reviewed: documented `dangerouslySetInnerHTML` example that reads `localStorage.theme` only, so false positive; 1 HIGH AE1 | **Allowed**, findings accepted by the owner |
| 2026-12-04 | `brand` (personal skill) | local copy | DO NOT INSTALL, score 87, exit 1; 5 HIGH AE1; 1 HIGH P6 (`scripts/inject-brand-context.cjs:304`), reviewed: builds a prompt from the user's own brand guidelines file, so false positive | **Allowed**, findings accepted by the owner |
| 2026-12-04 | `vercel-optimize` (personal skill) | local copy | DO NOT INSTALL, score 100, exit 1; 12 HIGH AE1; 1 HIGH P6 (`lib/support-topics.mjs:326`), reviewed: citation lookup in a rules table, so false positive; MEDIUMs (unpinned `npx skills`, no tool scope, EA2 in guidance text) | **Allowed**, findings accepted by the owner |
| 2026-12-04 | `design` (personal skill) | local copy | DO NOT INSTALL, score 100, exit 1; 2 CRITICAL TT3 (`scripts/logo/generate.py:249`, `:282`), reviewed: real data flow, not malware. The logo script loads `~/.claude/.env` and `~/.claude/skills/.env` and sends `ATLASCLOUD_API_KEY` / `MUAPI_API_KEY` / `UBERLLM_API_KEY` to `api.atlascloud.ai`, `api.muapi.ai`, `api.uberllm.dev`, which are not company-approved services; 9 HIGH AE1 | **Allowed**, findings accepted by the owner. Do not set those three keys unless the providers are approved |
| 2026-12-04 | ui-ux-pro-max | `16ee3db` | **Not scanned** | **Added** (optional, designer) without a scan, by explicit owner decision. MIT |
| 2026-12-04 | token-optimizer | `21c31fe` | Baselines only partly written (scan job stopped); not re-scanned | **Kept** as mandatory core, by explicit owner decision not to scan again |
| 2026-12-04 | ui-ux-pro-max | local copy (plugin v2.15.0) | Scanned after it was added: score 100, exit 1, `DO NOT INSTALL`. No CRITICAL findings; 11 HIGH reviewed: P1/AR2 (UX rule text in `data/ux-guidelines.csv`), PE3 (password-manager design notes and Next.js `.env.local` advice), E2 (a test that removes `GOOGLE_FONTS_API_KEY`), MP3/OH1 (example code in data and tests), all false positives; MEDIUMs: subprocess/`__import__` in tests, doc links in `flutter.csv` | Stays **Added** (owner decision above). Findings **not yet accepted** by the owner |
| 2026-12-04 | vercel-skills (vercel-labs/agent-skills, 7 skills) | `5a37a63` | Pinned commit is identical to the scanned local copies above, same scores: `composition-patterns` 20, `deploy-to-vercel` 7, `react-best-practices` 59, `react-native-skills` 46, `react-view-transitions` 7, `vercel-optimize` 100, `writing-guidelines` 0. License MIT (README) | **Added** (optional, developer), findings accepted by the owner. Pinned to `5a37a63`, one `git-subdir` pack per skill, so `vercel-cli-with-tokens` and `web-design-guidelines` are not installed |
