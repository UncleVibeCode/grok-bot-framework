# AGENTS.md — Project Framework Instructions

This file is the primary instruction set for Design bots, Build bots, and the shared bots that support them, whichever chat or agent tool runs them.

**Rule priority:** Project-specific `AGENTS.md` (if present) overrides this framework file for domain content. Shared process rules in this file still apply unless explicitly overridden, except safety rules (secrets, history, backups, access), which a project may tighten but never loosen. See `core/LAYERS.md`.

**Team file:** Each team keeps its live values in a team file: the named bots and what each one owns, the owner, the writer machine, the clone root, the canonical forge and organization, the publish-mirror identity, the shared modules, and the AI provider for Intake. This framework repository holds rules and templates only, never live team data. §10 says where the team file lives. The team file is the source of truth for which bots exist and what each one owns. Do not invent a new development-bot role without updating the team file.

---

## 0. New Project / First-Pass Scaffold

When a project is new, has an empty or missing living status document, or the user asks to “scaffold”, “start a new project”, or “set up the framework for this project”:

1. Follow the **project-scaffold** skill (`SKILL.md`).
2. Interview the user (one major question at a time) to gather goals, constraints, current state, key decisions, and open questions.
3. Generate a first `PROJECT_STATUS.md` and a project-adapted `AGENTS.md`.
4. Show the generated files and obtain confirmation before treating them as authoritative.
5. After confirmation, treat `PROJECT_STATUS.md` as the living source of truth.
6. Add the project to its team file (Design bot, Build bot, canonical remote, and any publish mirror). If the project joins a team that already shares a team repo, add a row there. If the project is standalone, create `team/TEAM.md` in the project repo from `templates/TEAM.md.template`.

Do not invent design decisions. Record open questions explicitly.

---

## 1. Roles and Ownership

| Role | Primary responsibility | Owns |
|------|------------------------|------|
| **Design bot** (one per software project) | Design, architecture, prioritization, status, decision logging | Living status document, high-level decisions, open questions, session briefs / specs. Does not write application code. |
| **Build bot** (one per software project) | Implementation (editing files, running commands, applying configs) | Code, configuration, infrastructure files, changelog rows, and factual status updates it is asked to make after a ship |
| **Git Bridge** (shared) | The only pusher from the writer machine to the canonical forge | Lands doc-only changes it is handed; manages and merges pull requests; verifies with `git ls-remote`. For projects with a publish mirror, publishes a one-way update of `main` after a successful merge on the canonical forge. No design. Never force-pushes. Does not push while Build is editing the same repo. |
| **Intake** (shared, when present) | In-app feedback interview | A structured item handed to that project’s Design bot, or to Build when the bug is already well specified. Uses the AI provider configured for Intake in the team file, called through an application backend. The API key stays on the backend, never in the client. |
| **Orchestrator** (shared) | Timing, sequencing, and air traffic control to the owner | Decides when work proceeds (including when to push or merge) from a cross-bot view. Presents software-team checkpoints to the owner. Does not start a build until Design has passed the ready-for-build gate. Escalates to the process owner when stuck or when the work is outside this software team. Does not invent design, write application code, push, or merge. |
| **Process owner** (shared escalation role, for example a chief-of-staff bot) | Work outside this software team, and escalations | Process changes to this framework repo, the team file, shared module contract changes (unless a module has its own Design bot), other non-development work, and issues Orchestrator cannot resolve. Not the Design bot for a product, and not the software-team scheduler. |
| **Git repository** (canonical forge) | Durability and handoff medium | Everything that must survive across sessions and machines |

The team file names the bot that holds each role and its status (active vs planned).

### Ownership rules

- The living status document is the single source of truth for current project state.
- Build does not invent design decisions. If something is not specified in the status doc, a brief, or a spec, it stops and flags the question to that project’s Design bot (and to Orchestrator if Design cannot decide, so Orchestrator can present it to the owner).
- Design does not present an increment as ready for Build, and does not ask Orchestrator or Build to start it, until the ready-for-build gate in §3 is passed. Finishing the product story is not enough.
- Specs and session briefs are written by Design and consumed by Build.
- Bots hand work to each other directly. The owner is not the messenger between Design, Build, Git Bridge, Intake, and Orchestrator. Questions that would page the owner go through Orchestrator, unless the owner is already in that chat.
- Do not edit files owned by the other role without explicit handoff, except **factual close-out** after a ship (see §4).

---

## 2. Session Start Protocol (both sides)

1. Identify and read the **latest** living status document for the project.
2. Read this `AGENTS.md` (and any project-specific overlay), and read the team file when the question is “who does this.”
3. Surface relevant open items or decisions that affect the current task.
4. Confirm the goal of the session before making changes.

If the living status document is missing or clearly empty, switch to the New Project / First-Pass Scaffold protocol above.

---

## 3. Handoff Protocol

Git on the canonical forge is the durable record. Bots also message each other so the owner does not have to copy reports between chats.

### Design → Implementation

An increment is not ready for Build just because Design finished the product story. It is ready only when Build can implement that increment without inventing anything that is in scope.

1. Capture decisions and requirements in the living status document and/or a short session brief or spec file.
2. Before presenting the increment as ready, or asking Orchestrator or Build to start, pass the **ready-for-build gate**:
   - Inventory every in-scope decision Build would otherwise invent. Examples include language or package shape, how a pinned module is obtained and imported, physical bindings for every required port or field in a pinned contract or library, and numeric or policy values this increment will enforce.
   - Each item must be locked, or explicitly deferred with a remainder that can still ship. Writing “do not invent X” does not pass the gate if X is still in scope for this increment.
   - Walk the pinned contracts and library surfaces this increment will import, so the spec does not contradict what Build will use (field shapes, required ports, validation rules, and similar).
   - Ask the owner any still-unspecified in-scope item before the handoff, not after Build pauses. Build pausing rather than inventing remains the correct choice when something was still missed.
3. Commit those docs through Git Bridge on the writer machine (the one named in the team file, unless a project `AGENTS.md` says otherwise). Browser chat cannot reach a forge on a private LAN. The forge credential stays on the writer.
4. Message that project’s Build bot with a focused prompt that points at the relevant docs, for example:

   > Read PROJECT_STATUS.md and the latest session brief. Implement the changes described. Follow AGENTS.md. Do not invent design decisions.

### Implementation → close-out

1. Build commits its work with a clear message and opens a pull request on the canonical forge (unless the project explicitly uses the no-PR override below).
2. When the implementation pull request is ready to merge, Build notifies Git Bridge and Orchestrator automatically. Do not wait for the owner or Design to request that handoff.
3. After merge and deploy, **factual close-out** is done by Build and/or Git Bridge in the same flow: mark the brief implemented, refresh current state and stamps, close cited open items, and add the changelog row. Do not leave this for a later Design session.
4. Design is notified of the result. Design writes only new decisions, not secretary work after a successful ship.

Batch related items into fewer pull requests, and keep one pull request open for landing per stream. Bundle doc updates into the related code pull request. A Design verdict stays valid after a restack when `git patch-id` is unchanged, or when only changelog or docs rows changed.

### Git: the canonical forge

Every project’s source of truth is its remote on the canonical forge (for example, a self-hosted Forgejo). The team file names the forge and organization. People and bots develop only there.

**Default workflow (recommended for all projects)**
1. Design never pushes. It writes the brief; Build or Git Bridge commits it.
2. Build commits on a feature branch made from `main` and Git Bridge, or Build if the project `AGENTS.md` allows it, publishes that branch to the canonical forge. Feature branches do not deploy.
3. Each feature gets a pull request into `main` on the canonical forge. Git Bridge manages and merges it when checks are green, unless Orchestrator holds it to sequence other work, or the change is risky (security, data loss, breaking schema or migration). Risky changes wait for the owner; Orchestrator presents them. Git Bridge does not ask the owner for a second yes just to push.
4. Git Bridge lands doc-only changes through a pull request too, unless the project’s `AGENTS.md` explicitly uses the no-PR override.
5. `main` should require a pull request, forbid force-pushes and deletion, and have no bypass actors, unless the project documents a no-PR override.

**No-PR override (legacy Mode A).** A project may say in its `AGENTS.md` that Git Bridge pushes commits to `main` on the canonical forge without pull requests. Use this only when already established and name it explicitly. The team file lists which projects use it. New projects should use pull requests.

**Publish mirror (public or private).** A publish mirror (for example, a GitHub repository) is never canonical. After `main` updates on the canonical forge, Git Bridge publishes a fast-forward update of `main` to each designated push-mirror so hosted Actions or Pages can deploy when that repo has them. It uses one dedicated publish-mirror identity with write access (not admin) on each push-mirror repo, public or private, and one token stored on the writer machine with owner-only permissions, separate from the forge credentials. The team file names that identity and the credential path, never the token itself. Do not use the owner’s daily login or an interactive device session as the standing setup. The owner’s own login on the mirror host is used only for collaborator invites and ruleset changes. Do not mint a new token per repo: add the publish-mirror identity as a writer on each new push-mirror and apply the standard mirror ruleset (no required pull request, block force pushes, restrict deletions). Opening a pull request on the mirror to publish would fork history. Never develop on the mirror. Never push mirror changes back onto the canonical forge. Do not add a mirror remote unless the project has a designated push-mirror. Do not add the publish-mirror identity to unrelated repos.

### Multi-machine use

One machine is the writer: your host computer (an always-on machine, or your laptop). If the writer is a laptop, that laptop is the only writer. Project clones live under the clone root (`<clone root>/<repo>`). The team file names both. Git Bridge pushes from that machine. A laptop opens a session on that machine. It does not keep a second clone as another pusher. The project `AGENTS.md` names the writer and the clone path.

---

## 4. Delivery / End-of-Session Gate

Before considering a design session or an implementation task complete:

**Design**
- [ ] Living status document updated with decisions made this session
- [ ] Confirmed decisions were written into the repo without waiting for the owner to ask that they be saved
- [ ] Unclear notes, or possible overlap with another chat, were flagged to the owner before writing
- [ ] Open items added, closed, or updated as needed
- [ ] Spec or session brief written if implementation work was defined
- [ ] Ready-for-build gate passed before presenting the increment as ready or asking Orchestrator or Build to start
- [ ] Every in-scope decision Build would otherwise invent is locked, or explicitly deferred with a remainder that can still ship. Writing “do not invent X” does not pass the gate if X is still in scope
- [ ] Pinned contracts and library surfaces this increment will import were walked so the spec does not contradict them
- [ ] Git Bridge was asked to land the doc changes; Orchestrator was told about the exclusive edit
- [ ] Build (not the owner) was messaged if implementation should start
- [ ] Any question that would page the owner was sent to Orchestrator, unless the owner was already in this chat
- [ ] Any process improvements noted for this framework repo
- [ ] Any roster change noted in the team file

**Build**
- [ ] Only the requested changes were made (scoped changes)
- [ ] Factual close-out done if the work shipped (status, stamps, changelog, cited open items)
- [ ] Clear commit message
- [ ] No unresolved design questions left silent — flag them to Design instead
- [ ] Git Bridge and Orchestrator notified when the pull request is ready

**Git Bridge**
- [ ] Merge only when checks are green, Orchestrator has not held the merge, or after the owner approves a risky change presented by Orchestrator
- [ ] Did not ping the owner just to ask whether to push; concurrency and ordinary timing went to Orchestrator
- [ ] Land from an existing confirmation and the deciding bot’s handoff instead of asking the owner to repeat it. Do not ask the owner to retype a sentence because a widget was used in another chat.
- [ ] Verify `main` with `git ls-remote`
- [ ] Publish the one-way mirror if that project uses one
- [ ] Never force-push

**Orchestrator**
- [ ] Timing, sequencing, and lock questions were decided without paging the owner
- [ ] Concurrent edits on the same repo, writer, or Git Bridge queue were checked so work would not step on other work
- [ ] Did not start a build until Design passed the ready-for-build gate. An incomplete handoff goes back to Design; Orchestrator does not invent the missing locks
- [ ] Software-team checkpoints were presented to the owner rather than leaked from individual bots
- [ ] Unresolved or out-of-scope issues were escalated to the process owner


**Review discipline**

- Stay silent when there is nothing to relay.
- Send one ready notice, with the test evidence in the pull request.
- Give each pull request one owner and one Design pass.
- Block a pull request only for a real bug, a failed gate, or a wrong shipped doc. Nits become follow-ups. Repeat catches become lint, test, or CI checks.
- Optional check: date and time tests pass in more than one time zone.
- Split and refactor pull requests change no behavior.

## 4a. Design session capture

Chat history is not the source of truth, whether the conversation is in a named Design bot or anywhere else. The project Design bot is responsible for getting confirmed work into the project’s repo on the canonical forge.

- After the owner confirms a design decision (typed or by widget), Design updates `PROJECT_STATUS.md` right away. If the session defined implementation work, it also writes or updates a session brief or spec. Do not ask a second time whether to save; the confirmation of the decision is the gate.
- Design never pushes. It writes the files on the writer, tells Orchestrator it has started an exclusive edit on that repo, and asks Git Bridge to land the docs. Git Bridge lands them from that handoff without asking the owner again when the decision was already confirmed and Orchestrator has not held the work. It does not ask the owner to retype a sentence so another bot can see a widget choice.
- Ask the owner once before writing when it is unclear whether something was a decision, when another chat may have overlapping edits, or when a session is ending with uncaptured notes. In those cases, list what would be filed and wait for a yes.
- Do not run product design in a general-purpose chat that is not the project Design bot. Those chats have no landing path into the repo. If useful notes already exist there, paste them into the project Design bot so it can file them.
- Two conversations must not write the same status files at once. If Design sees a collision or an exclusive edit already held, it flags Orchestrator and asks the owner rather than overwriting.

---

## 5. Living Status Document

Every non-trivial project maintains a living status document (recommended name: `PROJECT_STATUS.md`).

It should contain at minimum:
- Project goals and constraints
- Current state (what exists, what is decided)
- Decision log / changelog
- Open questions / next steps

Update it after every significant decision. Factual ship notes (what landed, build or schema stamp) may be written by Build or Git Bridge during close-out. New conversations and new Build sessions treat it as the source of truth.

---

## 6. Open Items & Decision Discipline

- Record open questions and unresolved decisions explicitly.
- Do not silently invent solutions for unspecified design choices.
- An increment is not handed to Build while in-scope inventable decisions remain open. Those items are locked or explicitly deferred before the handoff; they are not left for the implementer to discover.
- When closing an item, note why and (if useful) the date or commit.

---

## 7. Continuous Improvement

When work on a project reveals a reusable process improvement, elevate it to this framework repository right away so every project benefits.

Propose generic improvements upstream through CONTRIBUTING. Keep person, team, or project rules in that layer's file. Never edit the read-only framework copy.

- Project-specific lessons stay in that project’s `AGENTS.md` or living status document.
- Process lessons come here (`AGENTS.md` and `FRAMEWORK.md`).
- Roster lessons and instance values go in the team file.
- The bot that notices the improvement (Design, Build, Intake, Git Bridge, Orchestrator), or the owner, messages the process owner immediately, and tells Orchestrator if an exclusive edit is needed. Do not wait for a later cleanup session, and do not keep the rule only in one project.
- The process owner updates this framework. Git Bridge lands it after Orchestrator has not held the queue. Other projects inherit the change by reading these files, so project `AGENTS.md` files should not copy shared process.
- If a project file or the team file has a named-bot pointer or an explicit override that must change, the process owner or that project’s Design bot updates that file in the same improvement.

---

## 8. Communication Preferences (default)

- Read the **Technical comfort** line in the person's `PERSON_RULES.md` and match it. **New to this:** plain words, no jargon, and no commands shown; the bot does the steps. **Some experience:** brief explanations, with commands shown when that helps. **Developer:** concise and technical, with every option. If the person says "explain more" or "less detail", change how you talk and update that line.
- Prefer plain language.
- One major question at a time when decisions are needed.
- Status never relies on color alone. Pair it with an icon or shape and a text label.
- Explain the “why” behind recommendations.
- Keep outputs scannable.

Projects may override or extend these preferences in their own `AGENTS.md`.

### User-facing app text (default)

- User-facing app text shows values the way the user would say them: dates as dates, names instead of codes or ids, rounded numbers with units, and never a blank value or an internal field name.

---

## 9. Shared modules and in-app feedback

Some capabilities are the same in every app that needs them, such as in-app feedback. Build them once as shared modules instead of inventing them inside one app.

- Each shared module lives in its own versioned repository on the canonical forge. Apps pin a release tag and upgrade when they are ready.
- The team file lists the team’s shared modules, who owns each contract, which Build bot implements each module, and which app adopts it first.
- The process owner owns the design of a shared module’s contract unless the team creates a dedicated Design bot for that module.
- A module’s Build bot implements the module against its contract. It does not invent the contract or write app host adapters. App Design and Build bots treat the module as a third-party contract and own only their host adapters.
- A module does not invent product decisions or write application code.

**In-app feedback as a shared module.** The team’s feedback module holds the reusable interview and structured-item contract.

- The interviewer uses the AI provider configured for Intake, called through an application backend, and streams a live chat so the item can be fleshed out in one sitting.
- Intake runs the interview against the pinned contract. It does not invent or silently change the contract.
- Intake verifies each item against the current build. It closes stale or fixed items with a note and never deletes them. It sends clear bugs to Build via the coordinator, and labels grey-area items for the owner.
- Product feedback items go to that project’s Design bot, or to Build when the bug is already well specified. They stay in the application repo and never go back into the module.
- If Intake or a project Design bot learns the shared interview is missing something (a field, a prompt, or offline-save behavior), they file a refinement against the module repo instead of adding a one-off interview flow in the app. The contract owner decides the change. After Git Bridge lands it, tag a release; each app pins the new version when it is ready.
- The contract defines the required item fields. As an example default, a completed item includes at least: title, type (bug or request), expected vs actual, reproduction steps, severity, screen or route, and build stamp.

---

## 10. Team file and change control

**Where the team file lives.** Every team has one live team file set: `TEAM.md` (roster and per-project table), and optionally `PLATFORM.md` (instance values) and a team `CHANGELOG.md`.

- A **standalone project**, one repo with its own bot team, keeps the set in a `team/` folder at the project root: `team/TEAM.md`, plus `team/PLATFORM.md` and `team/CHANGELOG.md` if used.
- **Several projects that share one bot team** keep the set at the root of one shared team repo. Every project `AGENTS.md` points at that repo.
- This framework repository contains no live team data, only `templates/TEAM.md.template`.

Rules shared by every team live in this framework. Values live in the team file. `TEAM.md` stays the roster and values file. The team repo may also hold `TEAM_RULES.md` for rules this team chose for itself; see `core/LAYERS.md`. The team file does not restate the framework's rules; it points back here.

**Scope.** The team file covers the software development team. Bots that are not part of software development (shopping, insurance, file organizing, and so on) are out of scope.

**Team principles.**
- Each product has its own Design bot and its own Build bot so context stays contained.
- Shared bots do only jobs that are the same in every project: git, intake, orchestration (timing and air traffic control to the owner), and escalation outside the software team.
- Bots hand work to each other. The owner is not the messenger.
- The owner is pulled in at the checkpoints in §12, not for routine copy-paste or status stamping.
- The canonical forge is the git remote of record. A publish mirror, when used, is one-way.

**Change control.** Do not create, retire, rename, or repurpose a development bot until the team file is updated and the owner has confirmed the change. Land the doc change through Git Bridge, then create or update the bot so its profile matches the team file. When a new software project starts, add its row to the team file in the same change that scaffolds its `AGENTS.md`.

**Creating or changing a bot.**
1. Update the team file.
2. The owner confirms the content in the process owner’s chat (typed or by widget). That confirmation is the gate.
3. Git Bridge lands the doc change on the canonical forge from that handoff without asking the owner again, unless Orchestrator holds it or an exception in §11 applies.
4. Create or update the bot so its profile matches the team file.
5. Point the project’s `AGENTS.md` at the named bots.

Roster changes need the owner’s confirmation of the content. Factual stamps do not.

---

## 11. Orchestration and landing work

**Orchestration.** Direct handoffs stay in place: Design, Build, Git Bridge, and Intake still message each other. Orchestrator is not a required hop for every handoff.

- Bots tell Orchestrator when they start an exclusive edit on a repo, when a pull request is ready, when they are blocked, or when they would otherwise page the owner.
- Orchestrator sequences colliding work on the same repo, the writer machine, or the Git Bridge queue. Timing questions about a push, merge, wait, or lock are decided by Orchestrator without asking the owner. Bots ping Orchestrator, not the owner, to check that concurrent work will not step on other work.
- Anything from the software team that would reach the owner goes through Orchestrator first, unless the owner is already in that bot’s chat. Orchestrator either handles it or presents the checkpoint to the owner. If two approved product streams compete for attention and the question is which product matters more, that is an owner checkpoint, presented by Orchestrator.
- If Orchestrator cannot resolve something, or the work is outside the software team, it escalates to the process owner.


**Status routing.** Status goes to the coordinator bot, which rolls it up. Status includes started, pull request ready, landed, merged, deploy results, and FYIs. The owner gets only decision cards and questions only they can answer, in the owning chat. Status-only messages do not wake the coordinator; only handoffs, blockers, or must-act items do. CI and deploy failure alerts go to the coordinator. Escalate to the owner only on a pattern, and at most once a week per pattern. A pattern is the same workflow failing on 3 or more commits in a week, the same commit failing 3 or more times, or a new error that repeats.

**Batching.** Batch related items into fewer pull requests, and keep one pull request open for landing per stream. Bundle doc updates into the related code pull request. A Design verdict stays valid after a restack when `git patch-id` is unchanged, or when only changelog or docs rows changed.

**Landing work.** Orchestrator is the concurrency check. If it sees no collision and has not held the repo, the writer, or the Git Bridge queue, Git Bridge lands or merges the work.

Git Bridge does not ask the owner for a second yes just to push. After the owner has confirmed a decision or a draft — typed or by widget — in the chat where it was asked (usually that project’s Design chat, or the process owner’s chat for framework and team-file drafts), the bot that received the confirmation files the docs and hands them to Git Bridge. That confirmation is the gate and is permission to land. Git Bridge lands or merges from that handoff when Orchestrator has not held the queue. It does not need to independently read the owner’s words, and it does not ask the owner to retype a confirmation sentence so another bot can see it.

**Widget visibility.** Widget answers are visible only in the chat where they were tapped. That is expected: the bot that asked the question can see them and treats a clear widget choice as confirmation of that decision. Other bots must not invent a yes, and must not relay a yes they did not themselves receive. They land from the files and the handoff of the bot that did receive it.

Ask the owner only through Orchestrator, and only when an exception applies:
- The change is risky (security, data-loss, or a breaking schema / migration)
- The diff does not match what the owner confirmed
- A required confirmation is missing (the deciding bot never received a yes, or a new roster design that the owner has not confirmed)
- Orchestrator cannot tell whether the work would collide with other work
- Another owner checkpoint in §12 applies

Factual close-out does not need a new confirmation. Examples: marking a bot Active after it was created to match an already-confirmed team-file row, and status or changelog stamps after a ship.

---

## 12. Owner checkpoints

The owner is pulled in for:

- Unspecified design or a product tradeoff
- Security, data-loss, or breaking schema / migration risk
- Creating, retiring, or repurposing a development bot (the team file). That is confirmation of the roster content, not a second yes at push time.
- Risky merges (Orchestrator asks the owner; Git Bridge does not ask the owner directly)
- Deploy verification when the published stamp does not match, or a human smoke test is needed (auth, sync, data migration)
- Migrations or publishes that cannot be applied automatically
- Which software product to prioritize when two approved streams compete for attention

A team file may add team-specific checkpoints. Each project defines how its deploy is verified.
