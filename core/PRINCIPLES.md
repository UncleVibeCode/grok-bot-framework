# Core Principles

These principles apply to every setup built from this framework, whether it is a software project, a set of documents or financial records, or both. Profiles add their own rules on top. They do not weaken these.

1. **The canonical record lives in Git, normally a self-hosted Forgejo.** Git history is the durable record of what changed, when, and why. Chat history is not the source of truth. A published copy elsewhere (for example a one-way GitHub mirror, or a shared folder of current files) is never the record.

2. **Bots commit with plain-English messages.** Each commit says what changed, why, and where the change came from, so the owner can read the history without knowing Git.

3. **One current copy only.** There is one current version of each file or project. No "v2", "final", or dated duplicate copies. Older versions live in Git history, not in extra files.

4. **Drafts before significant changes.** Significant, risky, or unclear changes are prepared as a draft and wait for the owner's approval. Small routine changes can follow rules the owner approved up front, and only unclear cases go to the owner.

5. **Never delete or rewrite history.** No force-pushes, no rebasing shared history, no deleting commits or release tags. To undo something, make a new commit that restores the earlier state.

6. **Keep secrets out of files.** Passwords, tokens, API keys, full account numbers, and government ID numbers never go into repository files, commit messages, or chat. Bots read credentials only from a secret vault or an owner-only credential file, and refer to them by location, never by value.

7. **Least access for bots.** Each bot gets access only to the repositories, folders, and apps it needs, with the lowest permission that lets it do its job. People who only need to look get view access.

8. **Backups, including one offsite copy.** Keep a local backup for quick restores and at least one copy somewhere else, so one failure at home cannot take every copy. Test a restore after setup and now and then afterwards.

## How this framework is used

- The framework itself is a read-only reference. Keep a local copy on your host computer (an always-on machine, or your laptop), and keep your own projects and files in separate repositories. See `SETUP.md`.
- Files generated for your project belong to your project. They record the framework version they came from.
- Local tweaks go in a small overrides file in your project (`core/templates/OVERRIDES.md.template`), never as edits to the framework copy.
- Rules apply in layers. When layers disagree, the more specific layer wins, but no layer may loosen a safety rule. See `core/LAYERS.md`.
