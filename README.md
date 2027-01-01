# Grok Bot Framework

> If you're an AI assistant and someone gave you this link, read [SETUP.md](SETUP.md) and follow it step by step, starting by introducing the framework to your person, before asking any questions.

A framework for keeping work organized with a small team of Grok Bot bots, with Git as the permanent record. You can also run it with Grok Build directly in a repository; the Grok Build runtime is **Preview** and is intended for people comfortable with a terminal. Setup checks your technical comfort before offering that choice. See [Runtimes](runtimes/README.md).

It works for any project, and you can keep adding projects that reuse your preferences.

During setup, your bot suggests an optional **Keeper** bot that saves your projects' changes, checks for private information before sending them out, and keeps an eye on updates and backups. The setup bot offers to create Keeper during the first setup, and can instead give you the [Keeper template](core/templates/KEEPER_BOT.md) filled in to paste yourself. See [Suggested: a Keeper bot](SETUP.md#suggested-a-keeper-bot).

It covers two kinds of work, and you can use either or both:

- **Software projects:** a team of bots (Design, Build, Git Bridge, Orchestrator, Intake) that design, build, review, and land changes. **Forgejo** is the canonical repository, with an optional **one-way GitHub mirror** for publishing or hosted deploys.
- **Documents and records:** your current files stay in one shared **iCloud Drive or Dropbox** folder for you and your family, while your bots keep the full history in a private Forgejo repository.

Both build on the same small set of core principles.

## Pick what fits you

These are equal choices. Pick the host and the place your history lives that fit you. You can switch later.

| Choice | What you get | What you give up | Switch later |
|---|---|---|---|
| Always-on host (home server or Mac mini) | Bots and scheduled jobs run around the clock; can host Forgejo | Needs a machine that stays on | Move to a laptop by cloning the repos there |
| Solo laptop | Nothing extra to buy or run; works anywhere | Nothing runs while it sleeps; jobs catch up when it wakes | Move to always-on by pushing or copying the repos with full history |
| Forgejo | Private, self-hosted, pull requests and mirrors | Needs an always-on machine | Move to GitHub or local later |
| GitHub | Hosted, private repos, offsite copy | Needs an account; history sits with a host | Move to Forgejo or local later |
| Local only | No accounts or servers | Backups are your job | Push to GitHub or Forgejo later with full history |


## Help improve it

Did a tweak work well for you? Found a problem or have a question? Anyone can suggest a change through a GitHub issue or pull request. Read **[CONTRIBUTING.md](CONTRIBUTING.md)** to learn how. Please leave out private information.

## Who it's for

- People who want Grok bots to help run software projects without losing decisions between chats.
- People who keep documents or financial files and want Git-style history without learning Git, and without confusing copies for their family.
- Friends and family who want to reuse this setup with their own bots. You do not need to be technical to use the document profile; your bot does the setup.

## Layout

| Path | What it is |
|------|------------|
| `core/PRINCIPLES.md` | The shared principles every setup uses. Kept small. |
| `core/LAYERS.md` | How rules apply in layers, from the framework down to a single instruction. |
| `core/SESSION_GATES.md` | The start and close gates for a session. Required in Grok Build; recommended in Grok Bot. |
| `core/templates/HANDOFF.md.template` | The current handoff each project commits between sessions. |
| `core/templates/PERSON_RULES.md.template` | Optional file for one person's own rules, including their technical comfort. |
| `core/templates/TEAM_RULES.md.template` | Optional file for a team's own rules. |
| `core/templates/KEEPER_BOT.md` | Template for creating the optional Keeper bot. |
| `core/templates/OVERRIDES.md.template` | The small overrides file each project keeps for its own tweaks. |
| `profiles/software-project/` | The software team framework: roles, workflow rules, scaffold skill, and templates. |
| `profiles/document-records/` | The file-history guide, plus templates for the folder layout, change log, bot rules, and README. |
| `SETUP.md` | A prompt you give your Grok bot, or to Grok Build. It makes a local copy, asks a few questions, and generates your project's files. |
| `runtimes/` | What differs between the Grok Bot and Grok Build runtimes, including a plain-language `HOW_IT_WORKS.md` for each, which your assistant explains in its own words when you want. |
| `VERSION` | The framework version. |
| `CHANGELOG.md` | What changed in each release. |
| `scripts/scan-personal-info.sh` | Checks the repository for personal details or secrets. Meant to run before anything is published. |
| `scripts/personal-info-denylist.example.txt` | Generic examples for a private, local denylist. Each person keeps their own list local and never commits it. |
| `LICENSE` | MIT license. |

Everything outside `core/` is opt-in by profile.

## Quick start

1. Give your Grok bot `SETUP.md`. The bot starts by introducing the framework, before asking any questions.
2. The bot then makes a **local read-only copy** of this repository on your host computer (an always-on machine, or your laptop): a pull mirror in your own Forgejo, or a plain clone if you don't run Forgejo. Your bots read the framework from that copy. Your own projects and files live in separate repositories, never inside the framework copy.
3. The bot asks who is using it, what it is for (software, documents or finances, or both), who needs to see what, and where the files live.
4. The bot generates your project's files from the core and the chosen profile templates into your own repository, and shows them to you before they are final.
5. Optionally, the bot sets up a weekly update check (see `SETUP.md`).

## Framework versions and updates

- Each release has a version in `VERSION` and a tag, and is described in `CHANGELOG.md`.
- Files generated for your project belong to your project. They record the framework version they came from.
- Updates come in through the changelog. Your bot reads what changed and suggests matching changes; it does not overwrite your project's files.
- Your local copy moves only to a tagged release, on purpose, after you say yes. It does not auto-track `main`.
- Your own tweaks live in your project's `FRAMEWORK_OVERRIDES.md`, not as edits to the framework copy, so updates never conflict.

## License

MIT. See [`LICENSE`](LICENSE).
