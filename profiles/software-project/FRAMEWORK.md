# Project Framework — Full Description

This document expands on `AGENTS.md`. It is the reference for how the overall system is intended to work. The named bots, their status, and the team’s instance values live in the team file, not in this repo (see “Framework, team repo, and project repo” below).

---

## Design Goals of the Framework

- Work for **any** kind of project (applications, infrastructure, documentation, mixed).
- Support conversational design (a per-project Design bot) and agentic implementation (a per-project Build bot).
- Work the same whichever chat or agent tool the team uses.
- Keep process rules separate from domain content, and separate from the team’s live values.
- Let bots hand work to each other so the owner is not the messenger.
- Keep Git on the canonical forge as the durable shared memory, even though bots can also message each other.
- Support working from multiple machines against the same canonical remote, with one writer.
- Encourage continuous improvement of the process itself, including the bot roster.
- Provide a guided first-pass for new projects so the living status document starts useful rather than empty.
- Treat capabilities every app needs, such as in-app feedback, as shared modules rather than one-off features in the first app that needs them.

---

## Framework, team repo, and project repo

There are three kinds of repository. Keep their contents apart.

| Repository | Holds | Does not hold |
|------------|-------|---------------|
| **Framework** (this repo) | Process rules (`AGENTS.md`, `FRAMEWORK.md`), the scaffold skill (`SKILL.md`), and templates | Any live team data: bot names, machines, paths, accounts, modules |
| **Team repo** | The live team file set: roster, owner, writer machine, clone root, canonical forge and organization, publish-mirror identity, shared modules and their owners, AI provider for Intake, team-specific owner checkpoints, and a team changelog. It may also hold `TEAM_RULES.md`, the team's own rules | Process rules shared by every team (it points back to the framework) |
| **Project repo** | Project-adapted `AGENTS.md`, `PROJECT_STATUS.md`, session briefs, specs, domain docs, code | Shared process or the roster (it points at both) |

Where the team file set lives depends on how many projects share the bot team:

- **Standalone project.** One repo with its own bots keeps the set in a `team/` folder at the project root (`team/TEAM.md`, plus `team/PLATFORM.md` and `team/CHANGELOG.md` if used). The project repo is also its team repo.
- **Shared team.** Several projects served by one bot team keep the set at the root of one shared team repo. Every project `AGENTS.md` names that repo.

The same file names are used in both cases, so a standalone team can later move its `team/` folder into a shared team repo without rewriting it.

---

## Roles in Detail

The team file names who currently holds each role.

### Design bot (one per software project)
Best for:
- Exploring requirements and trade-offs
- Architecture and prioritization decisions
- Maintaining the living status document
- Writing clear specs or session briefs
- Passing the ready-for-build gate before handing an increment to Build
- Reviewing work after implementation
- Running the first-pass scaffold interview for new projects
- Asking the owner one question when a product decision is unspecified

Not for writing application code.

### Build bot (one per software project)
Best for:
- Making concrete changes to files and configuration
- Running commands and verifying results
- Implementing a well-specified task
- Working close to the target environment (for example inside a private network) or on the writer machine
- Factual close-out after a ship (stamps, changelog row, cited open items, current-state notes)

### Git Bridge (shared)
A bridge bot on the writer machine. Lands doc-only changes it is handed, checks that pushed branches are intact when asked, and verifies with `git ls-remote`. It manages pull requests and merges them when checks are green, unless Orchestrator holds the merge to sequence other work, or the change is risky (then Orchestrator asks the owner). It pings Orchestrator, not the owner, about concurrency or ordinary timing, and does not ask the owner for a second yes just to push. It can publish a one-way mirror of `main` after a successful merge on the canonical forge. It does not invent design, never force-pushes, and does not push while Build is editing the same repo.

### Intake (shared)
Best for interviewing an end user inside an application, using a live chat backed by the AI provider configured for Intake, until a bug or request is fully specified. The API key stays on an application backend, never in the client. Then it hands the structured item to that project’s Design bot, or to Build when no product decision is needed.

### Orchestrator (shared)
Best for sequencing work across Design, Build, Git Bridge, and Intake; deciding timing questions such as when to push; and being the air-traffic controller for what reaches the owner from this software team. Does not start a build until Design has passed the ready-for-build gate. Not for design, implementation, pushing, or merging.

### Process owner (shared escalation role)
Best for work outside the software development team, process changes to this framework, changes to the team file, shared module contracts that have no dedicated Design bot, or an escalation from Orchestrator. A team may give this bot a name of its own, such as “Office Manager.” Not a substitute for a project Design bot or for Orchestrator.

### Git repository (canonical forge)
The durable shared memory and the system of record. Chat history is not the source of truth.

---

## Recommended Project Layout (minimal)

```
project-root/
├── AGENTS.md                 # Project-adapted instructions (starts from framework)
├── PROJECT_STATUS.md         # Living source of truth
├── session_briefs/           # Optional handoff documents
├── specs/                    # Optional detailed specs
├── team/                     # Standalone projects only: live team file set
└── … (code, config, domain docs)
```

Projects are free to add more structure. The framework only requires a clear living status document and an `AGENTS.md`. The project `AGENTS.md` must name its team repo (or `team/TEAM.md` if standalone), Design bot, Build bot, writer machine, clone path, canonical remote, and publish mirror if any.

---

## First-Pass Scaffold

New projects (or projects newly adopting this framework) should go through the guided scaffold described in `SKILL.md` and referenced in `AGENTS.md` §0.

Outcome of a successful first pass:
- A populated `PROJECT_STATUS.md` the user has confirmed
- A project-adapted `AGENTS.md` that keeps shared process rules and adds only domain content
- A new row in the team file: in the shared team repo, or in a new `team/TEAM.md` for a standalone project
- Explicit open questions rather than invented decisions

---

## Handoff Patterns

Every Design → Build handoff, lightweight or structured, must pass the ready-for-build gate in `AGENTS.md` §3. Design does not present an increment as ready just because the product story is written. Orchestrator does not start a build until that gate is passed. Build pausing rather than inventing remains the correct choice if something was still missed.

### Lightweight
Update `PROJECT_STATUS.md` with the decision, then message Build to read it and implement.

### Structured
Write a short session brief or spec file, commit it through Git Bridge, then point Build at that file.

### Pull request
Build opens an implementation pull request on the canonical forge. When it is ready to merge, Build notifies Git Bridge automatically. Git Bridge manages and merges it. Docs-only pull requests are opened and managed by Git Bridge, not Build.

### Multi-step
Break work into small, reviewable increments. Update status after each increment. Factual close-out after a ship is Build/Git Bridge work, not a later Design-chat chore.

---

## End-to-end flow

1. A user talks to Intake in the app, or the owner talks to that project’s Design bot.
2. Intake produces a structured item. Well-specified bugs go to Build. New behavior or unclear UX goes to Design.
3. Design updates `PROJECT_STATUS.md` and the session brief, passes the ready-for-build gate in `AGENTS.md`, then messages Build directly. Orchestrator does not start a build until that gate is passed.
4. Build implements, runs the project’s checks, opens a pull request on the canonical forge, and notifies both Git Bridge and Orchestrator.
5. Git Bridge merges when checks are green, unless Orchestrator holds the merge to sequence other work, or the change is risky (then Orchestrator asks the owner).
6. Factual close-out is part of merge and deploy, not a later design-chat chore: mark the brief implemented, refresh current state, record schema or build stamps, close cited open items, and write the changelog row.
7. After `main` is updated on the canonical forge, Git Bridge publishes a fast-forward update to each designated push-mirror (public or private) using the dedicated publish-mirror identity, so hosted Actions or Pages can run when that repo has them. Never develop on the mirror or push back the other way.
8. Verify the deploy the way the project defines (for example, fetching a published version stamp). Orchestrator pings the owner only if the stamp does not match, or if the change needs a human smoke test.

Orchestration, landing, and widget-visibility rules are in `AGENTS.md` §11. Owner checkpoints are in `AGENTS.md` §12.

---

## Delivery Gates (summary)

See `AGENTS.md` §4 and §4a. The gates exist to prevent:
- Lost decisions
- Unspecified work being invented
- Increments being presented as ready for Build while Build would still have to invent something in scope
- Status drifting from reality
- Incomplete handoffs
- The owner being used as the messenger between bots
- Design staying only in chat while overlapping conversations diverge

Confirmed decisions are written into the living status document automatically; Design asks the owner before writing only when a note may not be a decision, or when chats may overlap. Design never pushes: Git Bridge lands the docs.

---

## Canonical forge and publish mirror

1. The canonical repo lives on the team’s canonical forge (for example, a self-hosted Forgejo).
2. One host computer (an always-on machine, or your laptop) is the writer. If the writer is a laptop, that laptop is the only writer. It holds the clones Build works in under the clone root, and it holds the credential for the private forge. The team file names the machine and the clone root.
3. Pull before starting significant work. After finishing, Git Bridge merges and updates the canonical forge from that machine once Orchestrator has not held the work. Ordinary lands do not wait for a second yes from the owner.
4. Avoid long-lived divergent local branches, and do not treat a laptop clone as a second pusher.

Browser Design chat cannot reach a private LAN forge. Git Bridge on the writer lands those doc commits.

Internal projects stop at the canonical forge. Apps that deploy from a hosted service add one last step: a one-way fast-forward of `main` (or a release tag) to a publish mirror (for example, GitHub) so hosted Actions or Pages can deploy. Two-way sync is not allowed. Git Bridge does that publish with one dedicated publish-mirror identity, not the owner’s daily login. Its token lives on the writer machine and is reused for every mirror repo. Each mirror `main` uses the same ruleset shape: no required pull request, block force pushes, restrict deletions. The team file names the identity, the credential path, and which projects have a mirror.

A project may keep the older no-PR “Git Bridge pushes straight to `main`” workflow only if its `AGENTS.md` says so explicitly.

---

## Shared modules and in-app feedback

Capabilities that every app needs belong in shared modules, each in its own versioned repo on the canonical forge and pinned by release tag in each app. The first app that needs one adopts the module after its contract exists, rather than inventing the flow inside that app’s repo. `AGENTS.md` §9 has the rules.

In-app feedback is the standard example. The interviewer streams a live chat (through the AI provider configured for Intake, via an application backend) so a bug or request can be fleshed out in one sitting. Completed product items flow into that project’s Design → Build → Git Bridge loop. They do not go back into the module.

The process owner owns the shared contract unless the module has a dedicated Design bot. Intake runs interviews and does not change the contract. When a project learns the shared interview is missing something, its Design bot or Intake files a refinement against the module repo. After that change lands, tag a release; each app pins the new version when it is ready.

Two loops stay separate. **Product feedback** stays in the application repo. **Module refinements** go to the module repo. Project-specific product decisions never go into the module.

The team file lists the actual modules, their owners, their Build bots, and their adopters.

---

## Relationship to Domain-Specific Rules

Infrastructure constraints, application architecture rules, security priorities, family-access requirements, etc. belong in the **project’s** `AGENTS.md` and living status document.

This framework stays silent on those topics so it remains reusable across any kind of work.

When a project learns a reusable process improvement, elevate it here right away (message the process owner) instead of leaving it only in that project. Project `AGENTS.md` files should not copy shared process.
