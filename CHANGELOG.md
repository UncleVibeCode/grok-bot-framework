# Changelog

All notable changes to this framework. Versions follow semantic versioning, and each release is tagged.

Projects record the framework version their files came from. To pick up a later release, read the entries between your version and the new one, and decide which changes to adopt. Framework updates never overwrite a project's own files.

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
