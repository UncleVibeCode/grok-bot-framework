# Grok Build mapping

**Runtime:** Grok Build · **Framework version:** 1.4.0 (draft)

How each framework concept works when you run Grok Build directly. Links go to the Grok Build documentation. Anything marked **unverified** was not confirmed in those docs; check it on your own version with `grok --version` and `grok --help`.

| Framework concept (Grok Bot) | Grok Build form | Basis |
|---|---|---|
| Several specialized bots, each with its own chat | One agent per session. Use a separate session per role (Design, Build, review) when roles must stay independent. A session can start subagents for side tasks: built-in types are `general-purpose`, `explore` (read and search only), and `plan` (drafts a plan, no edits). Custom types go in `.grok/agents/`. | [Subagents](https://docs.grok.com/build/features/subagents) |
| Bot chats, and bots messaging each other | Files in the repository: `PROJECT_STATUS.md`, session briefs, a `handoffs/` folder. Or issues and pull request comments on your forge. Inside one session, agents can message each other (Grok Build 2.0 and later), but a message from another agent is never your request or approval. Separate sessions do not message each other. | [Agent messaging](https://docs.grok.com/build/features/agent-messaging) |
| [Session gates](../../core/SESSION_GATES.md): start with "Start a session.", close with "Close out this session." | Recommended in Grok Bot; required in Grok Build. The generated `AGENTS.md` starts every session with the start gate. You trigger the close gate, and scheduled Keeper runs do both automatically. The committed `HANDOFF.md` carries the result. | Framework rule; [AGENTS.md](https://docs.grok.com/build/features/project-rules) |
| Standing bot instructions | `AGENTS.md` in the repository, loaded automatically every session. `CLAUDE.md` and `.grok/rules/*.md` are read too. `--rules` adds rules for one run. | [AGENTS.md](https://docs.grok.com/build/features/project-rules) |
| Routines and scheduled tasks | cron or a systemd timer that starts a headless session with `grok -p`. `/loop` repeats a prompt only while that session stays open, so it is not a replacement for a schedule. | [Headless and scripting](https://docs.grok.com/build/cli/headless-scripting), [Background tasks](https://docs.grok.com/build/features/background-tasks) |
| Bot memory | Repository documents are the memory: status, decisions, rule layers. Grok Build has cross-session memory (`/remember`, `/memory`, `grok memory clear`, `--no-memory`, `[memory] enabled`), but treat it as a convenience, never as the record. Where memory files are stored is **unverified**. | [Modes and commands](https://docs.grok.com/build/modes-and-commands), [CLI reference](https://docs.grok.com/build/cli/reference), [Settings reference](https://docs.grok.com/build/settings/reference) |
| Skills | Skills in `.grok/skills/` or `~/.grok/skills/`, each a folder with `SKILL.md`. User-invocable skills appear as slash commands. | [Skills, plugins and marketplaces](https://docs.grok.com/build/features/skills-plugins-marketplaces) |
| Keeper bot | A scheduled headless Keeper session. See [templates/KEEPER_SESSION.md](templates/KEEPER_SESSION.md) and [schedule/](schedule/). | [Headless and scripting](https://docs.grok.com/build/cli/headless-scripting) |
| Approval cards and owner decisions | Interactive sessions: permission modes (Ask, Auto, Always-approve) decide which tool calls prompt you, and the `AGENTS.md` stop-and-ask rules decide which decisions must come to you. Headless runs: `--permission-mode dontAsk` silently denies anything without an explicit allow rule, so the run records the question and stops. `--allow` and `--deny` set rules per run, and `deny` always wins over `allow`. | [Permissions](https://docs.grok.com/build/features/permissions), [Enterprise: permissions](https://docs.grok.com/build/enterprise#permissions) |
| Least access | Permission rules plus the sandbox. The sandbox is off by default; profiles include `workspace`, `read-only`, and `strict`. | [Sandbox](https://docs.grok.com/build/features/sandbox) |
| Connected apps | MCP servers, added with `grok mcp add`, in `~/.grok/config.toml`, or per project in `.grok/config.toml` with `--scope project`. Secrets stay in environment variables. | [MCP servers](https://docs.grok.com/build/features/mcp-servers) |
| Guardrails that always run | Hooks: scripts on events such as `PreToolUse`, which can deny a tool call. Project hooks need trust first. A hook that crashes or times out allows the call unless `failClosed` is set, so do not rely on hooks alone for safety. | [Hooks](https://docs.grok.com/build/features/hooks) |
| Plan before changing | Plan mode: only Markdown files can be edited until you approve the plan. | [Modes and commands](https://docs.grok.com/build/modes-and-commands) |
| Parallel work without collisions | Sessions can run in separate git worktrees (`-w`, `--worktree`). | [Sessions](https://docs.grok.com/build/features/sessions) |
| Solo laptop | cron entry or a systemd user timer with `Persistent=true`, so a missed run happens once after wake. Headless runs need a saved sign-in or `XAI_API_KEY`. Whether a saved sign-in is available to cron on every system is **unverified**. | [Getting started](https://docs.grok.com/build/overview) |
| Always-on host | A systemd user timer on a Linux host. Scheduled runs happen on time. | [Headless and scripting](https://docs.grok.com/build/cli/headless-scripting) |

## Headless runs: practical notes

These come from real use of Grok Build 2.0 and are **not all in the docs**:

- Give the prompt with `-p` **or** `--prompt-file`, never both. Grok Build 2.0 rejects the combination. `--prompt-file` is **unverified** in the docs; the wrapper in [schedule/run-keeper.sh](schedule/run-keeper.sh) uses `-p` with the prompt read from a file, which avoids the question.
- An exit code of 0 does not prove success. With `--output-format json`, also check that `is_error` is false. The JSON fields are **unverified** in the docs.
- `deny` rules beat `allow` rules. This matches the permissions docs.
- Headless `dontAsk` needs write access to Grok Build's own state folder (normally `~/.grok/`) so it can compact long sessions. The sandbox docs say `~/.grok/` stays writable under sandboxed profiles, but permission rules are separate. Allow writes there narrowly, and do not add a deny rule for `~/.grok/`. The exact allow rule needed is **unverified**; test it with a long run.
- Pass `--no-auto-update` in scheduled runs, so a background update check does not change the version mid-run. This is in the headless docs.
- `--max-turns` caps how long a run can go. `--cwd` sets the working directory.
