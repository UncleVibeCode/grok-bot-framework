# Grok Bot Framework

> If you're an AI assistant and someone gave you this link, read [SETUP.md](SETUP.md) and follow it step by step, starting by asking your person the first question there.

A framework for keeping work organized with a small team of Grok Bot bots, with Git as the permanent record.

It covers two kinds of work, and you can use either or both:

- **Software projects:** a team of bots (Design, Build, Git Bridge, Orchestrator, Intake) that design, build, review, and land changes. **Forgejo** is the canonical repository, with an optional **one-way GitHub mirror** for publishing or hosted deploys.
- **Documents and records:** your current files stay in one shared **iCloud Drive or Dropbox** folder for you and your family, while your bots keep the full history in a private Forgejo repository.

Both build on the same small set of core principles.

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
| `core/templates/OVERRIDES.md.template` | The small overrides file each project keeps for its own tweaks. |
| `profiles/software-project/` | The software team framework: roles, workflow rules, scaffold skill, and templates. |
| `profiles/document-records/` | The file-history guide, plus templates for the folder layout, change log, bot rules, and README. |
| `SETUP.md` | A prompt you give your Grok bot. It makes a local copy, asks a few questions, and generates your project's files. |
| `VERSION` | The framework version. |
| `CHANGELOG.md` | What changed in each release. |
| `scripts/scan-personal-info.sh` | Checks the repository for personal details or secrets. Meant to run before anything is published. |
| `scripts/personal-info-denylist.example.txt` | Generic examples for a private, local denylist. Each person keeps their own list local and never commits it. |
| `LICENSE` | MIT license. |

Everything outside `core/` is opt-in by profile.

## Quick start

1. Give your Grok bot `SETUP.md`.
2. The bot's first step is a **local read-only copy** of this repository on your always-on machine: a pull mirror in your own Forgejo, or a plain clone if you don't run Forgejo. Your bots read the framework from that copy. Your own projects and files live in separate repositories, never inside the framework copy.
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
