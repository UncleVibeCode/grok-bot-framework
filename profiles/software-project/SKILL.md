---
name: project-scaffold
description: >
  Walk the user through the first pass of a new project. Use when the user says
  "start a new project", "scaffold this project", "set up project docs", "initialize
  the framework for this project", or when PROJECT_STATUS.md is missing/empty and
  the conversation is clearly beginning a new body of work.
---

# Project Scaffold

Guided first-pass setup for any project that adopts this framework.

## When to run

- User explicitly asks to start or scaffold a project.
- A project directory exists but has no meaningful `PROJECT_STATUS.md` yet.
- User is migrating an existing effort onto this framework.

Do **not** run this for routine work on an already-populated living status document.

## Goals of the first pass

1. Capture enough context that future Design and Build sessions can start productively.
2. Produce a usable `PROJECT_STATUS.md`.
3. Produce a project-adapted `AGENTS.md` that keeps the shared process rules and adds only the domain-specific content needed.
4. Leave open questions explicitly listed rather than inventing answers.
5. Record the project in its team file (Design bot, Build bot, canonical remote, optional publish mirror): the shared team repo if the project joins an existing team, or a new `team/TEAM.md` in the project repo if it is standalone.

## Interview style

- Ask **one major question at a time**.
- Prefer plain language.
- Offer reasonable defaults when the user is unsure; never invent critical design decisions.
- After gathering answers, generate the files and show them for confirmation before treating them as authoritative.

## Recommended question sequence

Ask only what is needed. Skip questions the user has already answered in the conversation.

1. **What is this project?**  
   One or two sentences: purpose, who it is for, current stage (idea / early / active / maintenance).

2. **What are the hard constraints or non-negotiables?**  
   Examples: data integrity, security, zero client software for family, budget, timeline, “must run on existing hardware”, etc.

3. **What already exists?**  
   Code, configs, hardware, accounts, prior decisions, existing docs or repos.

4. **What are the key decisions already made?**  
   Record them so they are not re-litigated later.

5. **What are the open questions or next steps?**  
   Explicit list. Number them.

6. **Any communication or working-style preferences beyond the framework defaults?**  
   Optional. Most projects can keep the defaults.

7. **Does this project join an existing team, or is it standalone?**  
   If it joins a team that already shares a team repo, get that repo’s URL; the writer machine, clone root, canonical forge, shared bots, and publish-mirror identity come from there. If it is standalone, it gets its own team file set in a `team/` folder in the project repo, created from `templates/TEAM.md.template`, and you collect those values in the next questions.

8. **Where will the Git remote live?**  
   The canonical forge named in the team file is canonical. Ask whether this project also needs a one-way publish mirror (for example, GitHub) for a hosted deploy.

9. **What should the Design bot and Build bot be called?**  
   Default to “<Project> Design” and “<Project> Build”. Do not create the bots until the team file is updated and the owner confirms.

## What to generate

After the interview (or from information already present in the conversation):

### 1. `PROJECT_STATUS.md`

Populate the standard sections:

- Project goals
- Current state
- Key decisions / decision log (with dates if known)
- Open questions / next steps
- Framework feedback (process discoveries to merge upstream)

Use the template in `templates/PROJECT_STATUS.md.template` as the structural guide. Do not leave critical sections empty if the user has given the information.

### 2. Project-level `AGENTS.md`

Start from the framework `templates/AGENTS.md.template` and add a clear **Project-specific** section that contains only:

- Short project description
- Domain constraints / priorities
- Team repo (shared team repo URL, or `team/TEAM.md` if standalone)
- Named Design bot and Build bot
- Writer machine, clone path, canonical remote, and publish mirror if any (values copied from the team file)
- Any overrides to communication style or process
- Pointers to the living status document and important domain docs

Do **not** duplicate the entire process framework inside the project file. Keep process rules in the shared framework; keep domain content in the project file.

### 3. Optional first session brief

Only if the user already has concrete implementation work ready and the ready-for-build gate in `AGENTS.md` is met (every in-scope decision Build would otherwise invent is locked or explicitly deferred with a remainder that can still ship). Otherwise skip.

### 4. `.gitignore`

Create a `.gitignore` at the project root. At minimum it ignores `.DS_Store`; add build output, dependencies, and local env files as the project needs.

### 5. Team file row

In the same adoption change, record the project in its team file:

- **Joining a shared team repo:** add the project’s row to that repo’s `TEAM.md` per-project table, and add any new bots to it.
- **Standalone:** create `team/TEAM.md` in the project repo from the framework `templates/TEAM.md.template`, fill in the roster and platform values, and add the project’s row.

The owner confirms the roster before any bot is created. Do not put live team data in the framework repo.

## Confirmation step

Before declaring the project “on the framework”:

1. Show the generated `PROJECT_STATUS.md` (and `AGENTS.md` if created).
2. Ask the user to confirm or correct.
3. Once confirmed, treat `PROJECT_STATUS.md` as the living source of truth going forward.
4. Remind the user that significant future decisions should update that file.

## After scaffolding

- Suggest committing the new files to the project’s canonical remote (and the shared team repo, if the row went there) through Git Bridge.
- Note that future sessions (Design or Build) should begin by reading `PROJECT_STATUS.md`.
- If process improvements are discovered later, they belong in the framework repo, not only in the project.
