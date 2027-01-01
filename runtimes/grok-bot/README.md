# Grok Bot runtime

Grok Bot is the multi-bot assistant app this framework was first written for. Nothing in this folder changes how an existing Grok Bot setup works. It only collects, in one place, how the Grok Bot runtime is structured, so your bot can explain it to you.

- [HOW_IT_WORKS.md](HOW_IT_WORKS.md): the plain-language explanation of the structure and flow, in a simple version and a more detailed version.

## Session gates

The [session gates](../../core/SESSION_GATES.md) are recommended practice in Grok Bot. They match the existing session briefs and handoffs.

- **Start:** you say "Start a session." in the bot's chat. A bot can also run the start gate when another bot hands it work. It reads `HANDOFF.md` and the status files, tells you or the other bot where things stand, and flags unsaved leftovers.
- **Close:** you say "Close out this session." in the bot's chat. A bot can also run the close gate when it finishes a piece of work before handing it to another bot. It checks the work, has it saved to a branch through the usual writer (Keeper or Git Bridge), updates `HANDOFF.md`, and tells you in chat whether it is safe to close.
- Existing Grok Bot setups keep their current session starts and handoffs unless they choose to adopt the gates.

The rules themselves stay where they are: [SETUP.md](../../SETUP.md), [core/](../../core/), and the profiles under [profiles/](../../profiles/).
