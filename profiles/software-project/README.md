# Software Project Profile

**Purpose:** A generic, reusable framework and set of templates for running projects with Design bots, Build bots, and a small set of shared bots.  
**Scope:** Process rules and templates only. This profile holds no live team data. Each team’s roster and instance values live in its team repo, and project-specific content (domain rules, priorities, tech choices) lives in each project’s own files.

To start a new project, point a chat or agent at this framework (start with `SETUP.md` at the repository root), run the scaffold in `SKILL.md`, and generate the project’s documents from the templates here. It works the same whichever chat or agent tool you use.

---

## Framework vs team repo vs project repo

| Location | Contents |
|----------|----------|
| **This repo (framework)** | Ownership rules, session protocols, handoff patterns, the ready-for-build gate, delivery gates, landing and orchestration rules, the shared-module pattern, the first-pass scaffold, templates, and the continuous-improvement loop |
| **Team repo** | The live team file set made from `templates/TEAM.md.template`: named bots and their status, the owner, writer machine, clone root, canonical forge and organization, publish-mirror identity, shared modules and their owners, the AI provider for Intake, and a team changelog. Values only; it points back here for rules. |
| **Each project repo** | `AGENTS.md` (project-adapted), living status (`PROJECT_STATUS.md`), domain docs, code/config, session briefs |
| **Shared module repos** (if any) | Reusable implementations such as in-app feedback, versioned and pinned by each app |

**Where the team repo is.** If several projects share one bot team, they share one team repo, and every project `AGENTS.md` points at it. A standalone project keeps its team file set in a `team/` folder inside its own repo.

---

## Core files

| Path | Purpose |
|------|---------|
| `AGENTS.md` | Primary instruction file for Design bots, Build bots, and the shared bots |
| `FRAMEWORK.md` | Fuller description of the model, including the framework / team / project split |
| `SKILL.md` | Guided interview + first-pass generation for new projects |
| `templates/TEAM.md.template` | Starter team file for a new team repo or a standalone project’s `team/` folder |
| `templates/PROJECT_STATUS.md.template` | Starter living-status document |
| `templates/AGENTS.md.template` | Starter project-level AGENTS.md |
| `templates/session-brief.template.md` | Optional handoff document |
| `CHANGELOG.md` | Earlier changes to this profile, kept for reference (roster events go in the team changelog). Framework releases are in the root `CHANGELOG.md`. |

---

## How to adopt in a new project

1. Point a chat or agent at this framework (clone it or reference the latest version) and follow `SETUP.md`, which selects this profile.
2. Ask the project’s Design bot (or the process owner, if the Design bot does not exist yet) to scaffold the project with `SKILL.md`.
3. Decide whether the project joins an existing shared team repo or is standalone. A standalone project creates `team/TEAM.md` from `templates/TEAM.md.template`.
4. Run the first-pass interview and generate `PROJECT_STATUS.md` and the project `AGENTS.md` from the templates.
5. Add the project’s row to the team file (Design bot, Build bot, canonical remote, optional publish mirror). The owner confirms the roster before any bot is created.
6. Confirm the generated files.
7. Commit them to the project’s canonical remote (and the team repo, if shared) through Git Bridge.
8. From that point, every new conversation and every Build session starts by reading `PROJECT_STATUS.md`.

---

## Ongoing use

- **Design / decisions** → that project’s Design bot. Update living status.
- **Ready for Build** → Design passes the ready-for-build gate in `AGENTS.md` §3 before Orchestrator starts a build.
- **Implementation** → that project’s Build bot, pointed at the status doc and any session brief/spec.
- **Git / merges / mirrors** → Git Bridge.
- **In-app feedback** → Intake, then Design or Build.
- **Timing, sequencing, or something that would page the owner** → Orchestrator.
- **Work outside the software team, or an Orchestrator escalation** → the process owner.
- **Handoff medium** → git on the canonical forge, plus direct bot-to-bot messages. The owner is not the messenger.
- **Process improvements** → come back to this framework.
- **Roster changes and instance values** → the team repo.
- **Domain lessons** → stay in the project.

---

## Continuous improvement

When a real project reveals a better process pattern, improve *this framework* so the next project starts stronger. When the bot team should change, update the team file first and get the owner’s confirmation before creating or repurposing a bot. Keep live values out of this repo so it stays ready to reuse.
