# Grok Build runtime (Preview)

**Preview.** This runtime is intended for people comfortable with a terminal. Unattended runs can stop without anyone seeing it. The scheduled Keeper is off by default and requires a passed self-test before it is turned on.

Grok Build is the coding agent you run yourself, in a terminal, inside a repository on your computer. This folder holds what the framework does differently when you use Grok Build instead of, or alongside, Grok Bot. The shared core and profiles stay the same.

| File | What it is |
|------|------------|
| [HOW_IT_WORKS.md](HOW_IT_WORKS.md) | Plain-language explanation of the structure and flow, simple and detailed, for the assistant to explain in its own words. |
| [MAPPING.md](MAPPING.md) | How each Grok Bot framework concept maps to Grok Build, with links to the Grok Build docs. |
| [LIMITS.md](LIMITS.md) | What Grok Build cannot do that Grok Bot can, said plainly, and what to do instead. |
| [templates/AGENTS.md.template](templates/AGENTS.md.template) | Starter `AGENTS.md` for a project or records repository used with Grok Build. Grok Build reads `AGENTS.md` automatically. |
| [templates/KEEPER_SESSION.md](templates/KEEPER_SESSION.md) | The Grok Build Keeper: instructions for a scheduled headless session that looks after your repositories. |
| [templates/keeper-prompt.md](templates/keeper-prompt.md) | The short prompt each scheduled Keeper run starts with. |
| [schedule/run-keeper.sh](schedule/run-keeper.sh) | Wrapper that runs one headless Keeper session and checks the result. |
| [schedule/keeper.cron](schedule/keeper.cron) | Example cron entry, which suits a laptop or a Linux or macOS host. |
| [schedule/keeper.service](schedule/keeper.service), [schedule/keeper.timer](schedule/keeper.timer) | Example systemd user service and timer for an always-on Linux host, or a laptop with systemd. |

## Session gates

The [session gates](../../core/SESSION_GATES.md) are required in Grok Build. There are no bot-to-bot handoffs between separate sessions, so the committed `HANDOFF.md` is what the next session relies on.

- **Start:** the generated `AGENTS.md` tells every Grok Build session to run the start gate automatically on your first message, whether or not you say "Start a session." You can also say that phrase to run it again.
- **Close:** you say "Close out this session." before leaving. If you seem to be wrapping up without closing, the assistant suggests it once. Simply exiting the terminal does not run the close gate, so run it first.
- **Keeper health:** every start gate reads Keeper's local status file and report, and says plainly if Keeper failed, was cancelled, or has not run for more than twice its expected interval. See [Setting up the schedule](templates/KEEPER_SESSION.md#setting-up-the-schedule).
- **Scheduled Keeper:** each headless run starts with the start gate and runs the close gate automatically at the end. Its questions go into `HANDOFF.md` and its report.

## What Grok Build reads

From the Grok Build docs ([AGENTS.md](https://docs.grok.com/build/features/project-rules)):

- Rules load from global rules in `~/.grok/`, then from every directory from the repository root down to the working directory. Deeper files win on conflicts.
- In each directory it reads `AGENTS.md` (also `Agents.md`, `AGENT.md`), `CLAUDE.md` (also `Claude.md`, `CLAUDE.local.md`), and every `*.md` file in `.grok/rules/`. Files ignored by `.gitignore` are skipped.
- So put the project's rules in `AGENTS.md`. If a `CLAUDE.md` already exists, keep it short or make it point to `AGENTS.md`, so the two never disagree.
- `grok inspect` lists every rules file Grok Build found.

## Where settings live

From the Grok Build docs ([Settings](https://docs.grok.com/build/settings), [Skills](https://docs.grok.com/build/features/skills-plugins-marketplaces), [MCP servers](https://docs.grok.com/build/features/mcp-servers)):

- User settings: `~/.grok/config.toml` (or `$GROK_HOME/config.toml`).
- Project settings: `.grok/config.toml` in the repository. It only contributes MCP servers, plugins, and permission rules.
- Skills: `.grok/skills/` in the project (searched up to the repository root) and `~/.grok/skills/`. A skill is a folder with a `SKILL.md`.
- Custom subagent types: `.grok/agents/` or `~/.grok/agents/`.
- Hooks: `.grok/hooks/*.json` in the project (these need trust first, with `/hooks-trust` or `--trust`) and `~/.grok/hooks/`.
- Keep secrets out of all of these files. MCP servers can read a secret from an environment variable with `${VAR}`.
