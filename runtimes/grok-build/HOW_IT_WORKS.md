# How it works with Grok Build (Preview)

**Preview.** Explain that the Grok Build runtime is still a preview, and that unattended runs can stop without anyone seeing it.

**Runtime:** Grok Build · **Framework version:** 1.4.0 (draft)

This file is for the assistant, not a handout. When the person asks how this works, or accepts your offer to explain, explain it **in your own words**, pitched to their technical comfort level in `PERSON_RULES.md`. Do not paste this file at them unless they ask to read it. Offer the explanation; do not lecture. Offer again later if they seem unsure, and answer "how does this work?" whenever they ask.

- **New to this:** use the simple version. Plain words, no commands or file names unless they ask, two or three short turns, and check that it made sense.
- **Some experience:** use the simple version, then add the parts of the detailed version they seem curious about.
- **Developer:** use the detailed version, briefly, and offer the diagram.

Cover five things: what pieces exist, where things live, how a piece of work moves from request to done, who decides what, and how updates arrive. Be plain about what Grok Build cannot do compared with Grok Bot; see [LIMITS.md](LIMITS.md).

## Simple version

You work with Grok Build in a terminal window on your computer, inside the folder of the project you want to work on. There is one assistant in each session. If you want separate roles, like one session for planning and one for building, you start a separate session for each.

The assistant reads the project's instruction file, called `AGENTS.md`, every time it starts, so it knows your rules without being told again. Your projects and files live in their own folders, separate from this framework, and every saved change keeps a short note about what changed and why.

When you ask for something, the assistant reads the project notes and the rules, does the work or prepares a draft, and stops to ask you when a decision is yours. When it's done, the change is saved and the notes are updated. Because sessions don't message each other the way bots do, one session leaves its notes in the project files, or in an issue or pull request, for the next session to pick up.

Each new session starts by reading the note the last session saved, called `HANDOFF.md`, and tells you where things stand and whether anything was left unsaved. You can also ask for this by saying "Start a session." Before you leave, say "Close out this session." The assistant checks the work, saves it, and updates that note. This is required: if you just exit, the next session won't know what happened. If you seem to be wrapping up, the assistant will suggest closing properly.

You decide the goals, approve big or risky changes, and say yes before anything is shared or updated. You also choose how much the assistant may do without asking, through its permission settings.

Some jobs can optionally run on a schedule, like a weekly check for framework updates. That scheduled helper is called Keeper. It is off unless you turn it on, and it has to pass a short test first. When you start a session, the assistant checks whether Keeper's last run failed or was cancelled, or whether Keeper has missed its schedule. It runs only while your computer is on, and it can't ask you questions while it runs, so it writes down anything that needs you and stops.

Updates to this framework don't happen by themselves. Keeper checks once a week. If there is a new version, it tells you in a few lines what changed and waits for your yes.

## More detailed version

**What pieces exist**

- **You, the owner.** You approve decisions, risky changes, and anything irreversible.
- **Grok Build sessions.** One agent per session. A session can start subagents, which are helper sessions with their own context that report back to it. Subagents suit side tasks like exploring or drafting a plan. For separate roles with separate responsibility, such as Design and Build, use separate sessions, so one role's review is not done by the same session that did the work.
- **Roles as instructions, not separate bots.** A session takes a role by reading that role's instructions: for example "you are Design for this session". The roles and their ownership stay as the software profile describes them.
- **Keeper.** A scheduled headless Grok Build session that looks after the repositories: commits handed to it, the personal-info scan, the weekly update check, and backup checks.
- **Schedules.** cron or a systemd timer starts Keeper and other jobs as headless runs (`grok -p`). Scheduled Keeper is off by default until the person turns it on and `run-keeper.sh --self-test` passes.
- **Permission modes and rules.** They decide what a session may do without asking.

**Where things live**

- The **local read-only framework copy**, pinned to a release tag, as for every runtime.
- **Your own repositories**, separate from the framework copy. Git history is the permanent record.
- **`AGENTS.md`** in each repository, which Grok Build loads automatically. It points to the framework copy, the rule layers, and the runtime notes in this folder.
- **Rule layers:** the framework core and profile, `PERSON_RULES.md`, `TEAM_RULES.md`, the project's `FRAMEWORK_OVERRIDES.md`, then a single instruction from you for the current task.
- **Project status:** `PROJECT_STATUS.md` for software, `CHANGELOG.md` for documents. These files replace bot memory. Grok Build also has its own cross-session memory, but it is not the record; anything that must last goes into the repository.
- **Keeper health status:** `LAST_RUN.json`, by default in `~/keeper` outside the repositories. The Keeper report is at the location named in `AGENTS.md`. Neither the status file nor its self-test files are committed.
- **Skills** in `.grok/skills/`, and project settings in `.grok/config.toml`.
- **Handoffs and questions** in the committed `HANDOFF.md` at the root of each project, with details in session briefs, extra handoff files, issues, or pull request comments on your forge.

**How work moves from request to done**

1. You start Grok Build in the project folder and ask for something.
2. The session runs the start gate: it reads `AGENTS.md`, `HANDOFF.md`, `PROJECT_STATUS.md`, and the rule layers, and reports any unsaved leftovers.
3. If it is a Design session, it writes decisions into `PROJECT_STATUS.md` or a session brief, asks you about anything unspecified, and checks the ready-for-build gate.
4. The handoff to Build is the committed brief. You start a Build session, or the same session switches role only if you chose a single-session setup, and Build implements on a branch and opens a pull request.
5. A separate review, by a Design session or by you, checks the pull request.
6. The writer (Keeper, or the role named as writer) merges when the review passes and checks are green, unless the change is risky. Status and changelog are updated.

For documents, significant changes go to a draft first and wait for your approval.

**Starting and closing a session**

The [session gates](../../core/SESSION_GATES.md) are required.

- **Start gate:** triggered automatically on the first message of a session, because `AGENTS.md` requires it, or whenever you say "Start a session." It reads the latest `HANDOFF.md`, including one on a work branch, and the status files. It says where things stand and flags uncommitted leftovers. It also reads the last Keeper status and report, and warns if Keeper failed, was cancelled, or has not run for more than twice its expected interval (14 days for the default weekly schedule).
- **Close gate:** triggered when you say "Close out this session." The assistant suggests it if you seem to be wrapping up. Exiting Grok Build does not run it by itself. The assistant confirms deliverables, runs checks, commits everything to a work branch, updates and commits `HANDOFF.md`, and says whether it is safe to close or what is blocking.
- **Scheduled runs:** Keeper runs the start gate at the beginning and the close gate at the end of every run, without being asked, and puts its questions in `HANDOFF.md` and its report.

**Who decides what**

- **You:** the same decisions as in any runtime: goals, unspecified design, risky changes, updates, and anything irreversible.
- **In an interactive session,** Grok Build asks you in the terminal before actions that its permission mode doesn't already allow. The `AGENTS.md` stop-and-ask rules say which decisions must come to you even when the tool action itself is allowed.
- **In a headless run,** nobody is there to answer. With `--permission-mode dontAsk`, anything without an explicit allow rule is silently denied. So a scheduled run never waits for you: it writes the question to a file or issue, and stops.
- Your yes is written down where the next session can see it: in the status document, the brief, or the pull request. A yes given in one session is not visible to another unless it is recorded.

**How updates arrive**

- Each framework release has a tag and release notes in `CHANGELOG.md`.
- The scheduled Keeper run compares the newest release with your pinned version. If nothing is new, it stays quiet. If something is new, it writes a short summary to its report and tells you in the way you chose.
- Nothing is updated until you say yes. After a yes, the local copy moves to that tagged release, and each project decides which matching changes to adopt. Your own files are never overwritten.
- On a laptop, a missed weekly run happens once after the laptop wakes, and never piles up.

## Optional diagram

```mermaid
flowchart LR
  You([You]) -->|ask in terminal| S1[Grok Build session<br/>role: Design]
  S1 -->|writes brief| Repo[(Your repository<br/>PROJECT_STATUS, briefs)]
  Repo -->|next session reads| S2[Grok Build session<br/>role: Build]
  S2 -->|branch and pull request| Repo
  S2 -->|review| S3[Review session<br/>or you]
  S3 -->|passes| K[Keeper<br/>scheduled headless session]
  K -->|merge, scan, backups| Repo
  K -->|question or update summary| You
  Timer[cron or systemd timer] --> K
```
