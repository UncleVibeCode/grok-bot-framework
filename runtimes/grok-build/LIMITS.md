# What Grok Build cannot do that Grok Bot can

**Runtime:** Grok Build · **Framework version:** 1.4.0 (draft)

Say this plainly to the person during setup if they choose Grok Build, at their technical comfort level. Do not oversell.

| Grok Bot can | With Grok Build | What to do instead |
|---|---|---|
| Keep several named bots, each with its own ongoing chat, that you can message any time | A session is one agent working in one repository. Sessions are saved and can be resumed, but there are no standing named bots with their own inboxes. | Give each role its instructions in files, and start a session for the role you need. Resume a session with `grok --resume` if you want to continue it. |
| Let bots message each other and hand off work directly, so you are not the messenger | Separate sessions do not message each other. Only agents inside one session can (Grok Build 2.0 and later). | Handoffs go through committed files, issues, or pull request comments. You, or a schedule, start the next session. |
| Run routines on its own schedule, including while your devices are off | Grok Build has no built-in scheduler for unattended jobs. `/loop` only repeats while a session is open. | Use cron or a systemd timer on a computer that is on. On a laptop, jobs wait until it wakes. |
| Reach you on your phone or in chat apps with a question or approval card | An interactive terminal session asks you in the terminal. A headless run cannot ask anyone. Remote Control lets you follow and steer a session from the Grok Build phone app, but a `grok -p` run does not count as a running session for it. | Scheduled runs write questions to a file or issue. You read them the next time you open a session. |
| Keep memory across chats for each bot | Cross-session memory exists, but it is not a shared, reviewable record. | Keep decisions and status in the repository. |
| Work from chat without a terminal | Grok Build runs in a terminal, or in an editor that connects to it. | Fine for people comfortable with a terminal. For someone new to this, Grok Bot is usually the easier choice. |

Also different, not worse:

- Grok Build reads `AGENTS.md` and `CLAUDE.md` by itself, so project rules are always in front of it.
- Permission rules and the sandbox give fine control over what a session may do.

Items about phone and chat reach are based on the [Remote control](https://docs.grok.com/build/features/remote-control) page. Whether Grok Build can send you a message on its own when a scheduled run finishes is **unverified**; the schedule examples write a report file instead.
