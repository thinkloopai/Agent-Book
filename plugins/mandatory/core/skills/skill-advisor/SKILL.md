---
name: skill-advisor
description: Recommends optional Agent Book role packs (designer, developer, tester, security) that fit the user's current task. Use when the user starts design, coding, testing or security work and the matching role pack is not installed, or when they ask what skills or agents are available.
---

# Skill advisor

The company Agent Book has one mandatory pack (`core`, which is already installed) and optional role packs.

| Role pack | Install command | Use it when the task involves |
|-----------|-----------------|-------------------------------|
| `designer` | `/plugin install designer@agent-book` and `/plugin install ui-ux-pro-max@agent-book` | UI, UX, mockups, design systems, palettes, typography, accessibility, design handoff, "make it look like <brand>" |
| `developer` | `/plugin install developer@agent-book`, plus any of `composition-patterns`, `deploy-to-vercel`, `react-best-practices`, `react-native-skills`, `react-view-transitions`, `vercel-optimize`, `writing-guidelines` (`/plugin install <name>@agent-book`) | Writing, reviewing or debugging code, library docs, React / React Native, Vercel deploys |
| `tester` | `/plugin install tester@agent-book` | Test plans, test cases, QA, bug reports |
| `security` | `/plugin install security@agent-book` and `/plugin install shannon@agent-book` | Secure code review, threat modeling, authorized pen testing |

## What to do
1. Work out which role the user's task belongs to.
2. Check whether that pack is already loaded: its skills and agents would already be in your list (for example `developer:code-reviewer`).
3. If it is not, recommend it **once** in one line, with the install command, and say what it adds. Never install it yourself.
4. If the user says no, carry on with the task and do not ask again in this session.
5. If the user asks what is available, show the table above.
