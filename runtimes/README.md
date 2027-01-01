# Runtimes

This framework runs in two ways. You pick one, or both, during setup (see [SETUP.md](../SETUP.md)).

| Runtime | What it is | Folder |
|---------|------------|--------|
| **Grok Bot** | The multi-bot assistant app. You talk to a team of bots in chat, and they can message each other, run routines, and ask you with approval cards. This is the runtime the framework was first written for. | [grok-bot/](grok-bot/) |
| **Grok Build (Preview)** | The coding agent you run yourself in a terminal, in a repository on your computer. One agent works in each session, rules live in files, and scheduled jobs run as headless sessions from cron or systemd timers. | [grok-build/](grok-build/) |

**Preview:** Grok Build is a preview runtime. Unattended runs can stop without anyone seeing it, so its scheduled Keeper is off by default. See [SETUP.md](../SETUP.md#choose-the-runtime).

Both runtimes share the same core: [core/PRINCIPLES.md](../core/PRINCIPLES.md), [core/LAYERS.md](../core/LAYERS.md), [core/SESSION_GATES.md](../core/SESSION_GATES.md), the profiles, and the local read-only framework copy. Only the parts that really differ live here.

Each runtime folder has a **HOW_IT_WORKS.md**. It explains, in plain language, what pieces exist, where things live, how work moves from request to done, who decides what, and how updates arrive. It has a simple version and a more detailed version. Your assistant explains from it in its own words, pitched to your technical comfort level. It offers to walk you through it during setup, offers again if you seem unsure, and answers "how does this work?" at any time.

## Existing Grok Bot setups

If you already use this framework with Grok Bot, nothing changes. Grok Bot is the default runtime. You do not need to read or adopt anything in this folder unless you want to add Grok Build.

## Using both

You can use Grok Bot and Grok Build on the same projects. The repository stays the shared record, so both read the same `PROJECT_STATUS.md`, `AGENTS.md`, and rule layers. Keep one writer for each repository, as the core principles already require, and name it in the team file or `FRAMEWORK_OVERRIDES.md`. Both use the same `HANDOFF.md`. The session gates are required for every Grok Build session; Grok Bot sessions on a shared project should also use them, so a Grok Build session afterwards finds the current handoff.
