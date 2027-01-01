# Changelog

All notable changes to this framework. Versions follow semantic versioning, and each release is tagged.

Projects record the framework version their files came from. To pick up a later release, read the entries between your version and the new one, and decide which changes to adopt. Framework updates never overwrite a project's own files.

## 1.4.0 — draft, not released

### What's new

- Added a runtime choice. The framework now supports **Grok Bot**, the multi-bot assistant app it was written for, and **Grok Build**, the coding agent run directly in a repository (Preview). It is one repository and one release line, not a separate branch.
- `SETUP.md` asks early, after the technical-comfort questions, "Will you use Grok Bot, Grok Build, or both?" The answer is recorded as a Runtime line in `PERSON_RULES.md`. If no runtime is chosen, it is Grok Bot.
- Added `runtimes/README.md`, `runtimes/grok-bot/`, and `runtimes/grok-build/`. The shared core, layers, and profiles stay common; only what differs lives in `runtimes/`.
- Added a plain-language `HOW_IT_WORKS.md` for each runtime, with a simple version, a more detailed version, and an optional diagram. The assistant explains from it in its own words, pitched to the person's technical comfort. Once the runtime is chosen, setup offers "Want me to walk you through how this is set up?" instead of explaining unasked, offers again if the person seems unsure, and answers "how does this work?" at any time.
- Added Grok Build notes: `MAPPING.md` maps each framework concept to its Grok Build form with links to the Grok Build docs, and `LIMITS.md` says plainly what Grok Build cannot do that Grok Bot can.
- Added Grok Build templates: an `AGENTS.md` template with stop-and-ask rules and the explanation offer, a Keeper template for a scheduled headless session, and its starter prompt.
- Added schedule examples for the Grok Build Keeper: a wrapper script that checks the JSON result, a cron entry, and a systemd user service and timer.
- Added an optional Runtime section to the `PERSON_RULES.md` template, and an explanation line to the Keeper bot template.
- Mentioned the runtime choice in `README.md`.
- Added `core/SESSION_GATES.md`, shared by both runtimes. "Start a session." reads the previous handoff and status files and flags unsaved leftovers. "Close out this session." confirms deliverables, runs checks, commits work to a branch, updates a committed `HANDOFF.md`, and reports whether it is safe to close. The gates are required in Grok Build and recommended in Grok Bot.
- Added `core/templates/HANDOFF.md.template`. Setup now creates `HANDOFF.md` for Grok Build, offers it for Grok Bot, tells the person the two phrases, and offers to explain them.
- Added the session gates to both runtime descriptions, the `AGENTS.md` templates, the document rules template, and both Keeper templates. The scheduled headless Keeper runs the close gate at the end of every run and writes its questions to `HANDOFF.md` and its report. `run-keeper.sh` checks afterwards that the work is committed.

### Preview safeguards for Grok Build

- Marked the Grok Build runtime as **Preview**. Setup offers it only to people comfortable with a terminal or more experienced; everyone else is advised to use Grok Bot because unattended runs can stop without anyone seeing it. A person who still chooses Grok Build can do so with the scheduled Keeper off.
- Made the scheduled Grok Build Keeper off by default. Turning it on requires the person's yes and a passed `run-keeper.sh --self-test`, which checks permissions, a clean exit, `is_error: false`, and report writing. The cron and systemd examples refuse to run without a passed self-test.
- Added the local Keeper status file `LAST_RUN.json`, written for successful, failed, and cancelled runs and kept outside repositories or ignored. Every start gate reads it and the Keeper report, and warns about a failed, cancelled, or overdue Keeper run.

### Fixed after testing with Grok Build 2.0.31

- Changed the Keeper wrapper's permission model. Its narrow Bash allow rules cancelled headless runs when Keeper chained commands, because one segment that was not explicitly allowed cancelled the whole run. The wrapper now allows Read, Grep, Bash, and Edit, and denies specific actions. Deny rules always win over allow rules.
- The Keeper wrapper denies pushes, merges, rebases, resets, cleans, discarding file changes, moving or deleting branches, removing files, web fetches, web searches, and MCP tools. Explicitly denying web and MCP tools lets a headless run continue if Keeper tries one, instead of cancelling the whole run.
- Told Keeper to switch to its work branch with `git switch` before committing and never to commit on main. Denying every `git checkout` had also blocked creating a branch, which led one test run to commit on main.
- Told headless Keeper runs and Grok Build sessions to use simple shell commands and the Read and Grep tools, and to avoid loops, command substitution, and inline scripts, because a command that needs approval cancels a headless run. Added the same note to `core/SESSION_GATES.md`.
- Told the scheduled Keeper to find framework releases from the git tags on the local framework copy's origin, rather than from web pages or forge tools.
- Told the scheduled Keeper not to rewrite `HANDOFF.md` or its report only to change timestamps or repeat unanswered questions, not to edit a repository that has another session's unsaved work, and to stay within the listed repositories, the framework copy, and the report file.

### Upgrading

- Existing Grok Bot setups need no changes. Grok Bot stays the default runtime, and no existing file is rewritten.
- To adopt it, move the local framework copy to this tagged release after reading these notes, as usual. Your projects pick up the new `runtimes/` folder only if they choose to.
- Existing Grok Bot setups keep their current session starts and handoffs. To adopt the session gates, add `core/templates/HANDOFF.md.template` to a project as `HANDOFF.md` and point its assistant instructions at `core/SESSION_GATES.md`.
- Existing `PERSON_RULES.md` files do not need a Runtime line. Without one, the runtime is Grok Bot.
- People who want Grok Build can say so during setup, or later, and generate the Grok Build files beside their existing ones.

### Breaking changes

- None.

## 1.3.1 — 2026-12-29

Non-breaking.

- Added a suggested, optional **Keeper** bot to `SETUP.md`, offered after the person and team rules are set up. Keeper lands changes with plain-English notes, scans for personal information before every push, runs the weekly update check, checks backups and offsite copies, keeps `PERSON_RULES.md` and `TEAM_RULES.md` tidy, drafts improvement suggestions for the person's yes, and keeps the project list.
- Included paste-in descriptions and starter instructions for Keeper for each technical comfort level, and explained how Keeper fits a single laptop or a bigger setup with separate roles.
- Made Keeper part of the first setup: once the layers are created, the setup bot offers to create Keeper, creates it if it can, or gives the person a filled-in copyable template and steps to create it. It then hands repository upkeep to Keeper, or keeps those duties itself if the person declines.
- Added `core/templates/KEEPER_BOT.md`, linked from `SETUP.md` and `README.md`, and mentioned Keeper in the setup introduction and in `README.md`.

## 1.3.0 — 2026-12-29

Non-breaking.

- Setup now starts with a short plain-language introduction: the framework works for any kind of project, personal preferences are set once and reused, and the person can add another project anytime by saying "Set up a new project with the framework".
- Added an "Add another project later" section to `SETUP.md`. For each new project, the bot reuses the person's existing preferences, host and storage choices, and `PERSON_RULES.md` and `TEAM_RULES.md`; asks only what the new project is and who needs to see it; creates it at the currently pinned framework version; and adds it to the team roster if there is one.
- `README.md` now says near the top that the framework works for any project and that more projects can be added.

## 1.2.0 — 2026-12-29

- Added `core/LAYERS.md`, linked from the principles, README, and setup. Rules apply in layers: general, person, team, project, then a single instruction from the owner. The more specific layer wins, and no layer may loosen a safety rule.
- Added optional `PERSON_RULES.md` and `TEAM_RULES.md` templates under `core/templates`. `TEAM.md` stays the roster and values file. The team repo may hold `TEAM_RULES.md`.
- Setup now starts by working out how technical the person is, and records a Technical comfort line (new to this, some experience, or developer) in `PERSON_RULES.md`. That level sets how the bot talks and what it sets up. The software and document profiles read it for their communication defaults.
- Added a "Pick what fits you" table of equal host and storage choices to the README and setup. Setup Step 1 first asks whether the bots run on an always-on computer or on one laptop that sleeps. "Always-on machine" now reads as the host computer, which may be an always-on machine or a laptop.
- Added solo-laptop wording, and a laptop variant in the document-records guide.
- Setup Step 4 can generate the optional Person and Team files, and the tweaks question asks which layer each tweak belongs in.
- Promoted review, status, intake, and improvement practices into the software-project rules.
- Added a "Releases" section to `CONTRIBUTING.md`: every tagged version ships with release notes on GitHub and the upstream host in the same landing, matching `CHANGELOG.md`.

## 1.1.1 — 2026-12-29

- Added a note at the top of `README.md` telling an AI assistant that was given the repository link to read `SETUP.md` and follow it step by step.

## 1.1.0 — initial public release

- Added `core/PRINCIPLES.md`: the shared principles for every setup, including a canonical record, plain-English commits, drafts before significant changes, keeping history, no secrets in files, least access for bots, and backups.
- Added the `software-project` profile: roles, workflow rules, a scaffold skill, and templates. Its earlier history is kept in `profiles/software-project/CHANGELOG.md`.
- Added the `document-records` profile: a guide to keeping current files in a shared iCloud Drive or Dropbox folder while bots keep history in Forgejo, with templates for the folder layout, change log, bot rules, and README.
- Added `SETUP.md`: a setup prompt that asks what the person already has and offers three paths: Forgejo (their own or shared), GitHub without Forgejo, or local Git with nightly bundle backups. It covers the local read-only framework copy, setup questions, file generation, and a weekly update check. Forgejo pull mirrors should have automatic sync turned off or stay pinned to a release tag. An optional one-way publish mirror can publish from Forgejo to GitHub.
- Added `core/templates/OVERRIDES.md.template` for each project's own tweaks and update log.
- Added `scripts/scan-personal-info.sh` and a generic example denylist. Each person keeps their own denylist local and never commits it. The scanner also checks for secrets and allows the copyright holder's name on the LICENSE copyright line.
- Added `CONTRIBUTING.md`, GitHub issue forms, and a pull request template so anyone can suggest changes. Accepted changes are credited to the contributor.
- Added `CODE_OF_CONDUCT.md`, based on Contributor Covenant 2.1, and `SECURITY.md` for private security reports.
- Added a "Help improve it" section to `README.md` and a "Share what works" step to `SETUP.md`.
- Removed environment-specific details so the framework can be shared.
