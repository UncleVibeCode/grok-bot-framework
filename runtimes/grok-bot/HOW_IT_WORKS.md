# How it works with Grok Bot

**Runtime:** Grok Bot · **Framework version:** 1.4.0 (draft)

This file is for the assistant, not a handout. When the person asks how this works, or accepts your offer to explain, explain it **in your own words**, pitched to their technical comfort level in `PERSON_RULES.md`. Do not paste this file at them unless they ask to read it. Offer the explanation; do not lecture. Offer again later if they seem unsure, and answer "how does this work?" whenever they ask.

- **New to this:** use the simple version. Plain words, no file names unless they ask, two or three short turns, and check that it made sense.
- **Some experience:** use the simple version, then add the parts of the detailed version they seem curious about.
- **Developer:** use the detailed version, briefly, and offer the diagram.

Cover five things: what pieces exist, where things live, how a piece of work moves from request to done, who decides what, and how updates arrive.

## Simple version

You talk to your bots in chat. Each bot has a job. One might plan, one might do the work, and one, called Keeper, looks after saving changes and backups. You can have just one bot that does everything, which is common on a single laptop.

Your projects and files live in their own folders, separate from this framework. Every saved change keeps a short note about what changed and why, so you can always see the history or go back.

When you ask for something, the bot reads the project notes, does the work or prepares a draft, and asks you only when a decision is yours to make, like something risky or something that can't be undone. When it's done, the change is saved and the project notes are updated.

You can also say "Start a session." to a bot, and it will tell you where things stand and whether anything was left unsaved. When you're finished, say "Close out this session." The bot checks the work, saves it, and leaves a note for whoever continues. This is recommended in Grok Bot, and works alongside the way your bots already pass work to each other.

You decide the goals, approve big or risky changes, and say yes before anything is shared or updated. The bots handle the routine steps using rules you agreed to up front.

Updates to this framework don't happen by themselves. Once a week your bot checks for a new version. If there is one, it tells you in a few lines what changed and waits for your yes.

## More detailed version

**What pieces exist**

- **You, the owner.** You approve decisions, risky changes, and anything irreversible.
- **Bots, each with a role.** For software: a Design bot per project (design, priorities, status), a Build bot per project (implementation), Git Bridge (the only one that pushes and merges), Orchestrator (sequencing, and the one that brings you checkpoints), and optionally Intake (in-app feedback). For documents: one or more bots that keep file history. Keeper is the optional upkeep bot for commits, scans, backups, and update checks. A small setup can be one bot doing every role.
- **Routines.** Scheduled tasks, such as the weekly framework update check.
- **Approval cards.** How a bot asks you to choose or confirm something in chat.

**Where things live**

- The **local read-only framework copy** on your host computer (an always-on machine or your laptop), pinned to a release tag.
- **Your own repositories**, separate from the framework copy. Git history is the permanent record. Chat history is not.
- **Rule layers:** the framework core and profile, then your `PERSON_RULES.md`, then `TEAM_RULES.md`, then each project's `FRAMEWORK_OVERRIDES.md`, then a single instruction from you for the current task. The more specific layer wins, and no layer can loosen a safety rule.
- **Project status:** `PROJECT_STATUS.md` for software, and `CHANGELOG.md` for documents.
- For documents, current files are mirrored to a shared iCloud Drive or Dropbox folder, while history stays in the private repository.

**How work moves from request to done**

1. You ask a bot in chat.
2. The bot reads the project status, the rules, and the layers that apply.
3. Design decisions are written into the status document or a session brief and saved. For software, Design checks the ready-for-build gate before Build starts.
4. Build makes the change on a branch and opens a pull request. Design reviews it.
5. Git Bridge merges when the review passes and checks are green, unless the change is risky.
6. Status and changelog are updated. Bots hand work to each other directly, so you are not the messenger.

For documents, significant changes go to a draft first and wait for your approval. Small routine changes follow rules you approved up front.

**Starting and closing a session**

The [session gates](../../core/SESSION_GATES.md) are recommended in Grok Bot.

- **Start gate:** triggered when you say "Start a session." in a bot's chat, or when a bot receives a handoff from another bot and chooses to run it. The bot reads `HANDOFF.md` and the status files, summarizes where things stand and what is next, and flags a dirty working tree.
- **Close gate:** triggered when you say "Close out this session." in chat, or when a bot finishes work before handing it off. It confirms deliverables, runs the project's checks, commits or hands the work to Keeper or Git Bridge for a branch commit, updates and commits `HANDOFF.md`, and reports in chat whether it is safe to close. It does not merge without the approval the existing rules require. Bots still message each other with their usual handoffs.

**Who decides what**

- **You:** goals and priorities, unspecified design choices, risky changes (security, data loss, breaking schema or migrations), creating or retiring bots, framework updates, and anything irreversible.
- **Bots:** routine work under rules you set, sequencing, reviews, and factual close-out after a ship.
- A confirmation counts in the chat where you gave it. Other bots act on the handoff from the bot that received your yes.

**How updates arrive**

- Each framework release has a tag and release notes in `CHANGELOG.md`.
- The weekly check compares the newest release with your pinned version. If nothing is new, it stays quiet. If something is new, it summarizes what helps you and recommends taking it, skipping it, or waiting.
- Nothing is updated until you say yes. After a yes, the local copy moves to that tagged release, and each project decides which matching changes to adopt. Your own files are never overwritten.

## Optional diagram

```mermaid
flowchart LR
  You([You]) -->|ask in chat| Bots[Your bots<br/>Design, Build, Keeper...]
  Bots -->|read| Rules[Framework copy<br/>and rule layers]
  Bots -->|draft or question| You
  Bots -->|hand off to each other| Bots
  Bots -->|save with a plain note| Repo[(Your repositories<br/>Git history)]
  Keeper[Weekly check] -->|new release?| You
  Keeper -->|after your yes| Rules
```
