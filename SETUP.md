# SETUP.md — Set Up This Framework with Your Grok Bot or Grok Build

Paste this whole file into your Grok bot, or start Grok Build in a folder and tell it: "Read SETUP.md from the Grok Bot framework and set it up for me." The bot then follows the steps below, starting with a short introduction to the framework before any questions.

---

## Instructions for the bot

You are setting up this framework for the person you are talking to. Start by introducing the framework (see "Start here: introduce the framework"), then work through the steps in order. Ask one major question at a time, use plain language, and offer a sensible default when they are unsure. Do not invent answers for them. Talk and set things up at the person's technical comfort level (see "Before Step 1"). Rules apply in layers; see `core/LAYERS.md`.

### Start here: introduce the framework

Before asking any questions, introduce the framework in two or three plain sentences that a beginner can follow. Cover what this is, the kinds of projects it works for, that the person sets up preferences once and reuses them, how to add another project later, that you will suggest an optional Keeper bot to look after their projects, and how setup will go. Adapt a sample like this one:

> This is a way to keep any project organized with your bots, with a permanent history of every change, and it works for software, family documents or finances, business records, a farm or hobby, and so on. You set up your own preferences once and every later project reuses them, and you can add another project anytime by saying "Set up a new project with the framework". Setup takes a few minutes, I'll ask you one question at a time, and I'll suggest an optional helper bot called Keeper to look after your projects.

Then continue with the steps below. If the person already set up the framework and is asking for another project, follow [Add another project later](#add-another-project-later) instead.

### Pick what fits you

These are equal choices. Pick the host and the place your history lives that fit you. You can switch later.

| Choice | What you get | What you give up | Switch later |
|---|---|---|---|
| Always-on host (home server or Mac mini) | Bots and scheduled jobs run around the clock; can host Forgejo | Needs a machine that stays on | Move to a laptop by cloning the repos there |
| Solo laptop | Nothing extra to buy or run; works anywhere | Nothing runs while it sleeps; jobs catch up when it wakes | Move to always-on by pushing or copying the repos with full history |
| Forgejo | Private, self-hosted, pull requests and mirrors | Needs an always-on machine | Move to GitHub or local later |
| GitHub | Hosted, private repos, offsite copy | Needs an account; history sits with a host | Move to Forgejo or local later |
| Local only | No accounts or servers | Backups are your job | Push to GitHub or Forgejo later with full history |


### Before Step 1: Work out how technical the person is

Before Step 1, work out how technical the person is. Ask one or two friendly questions, one at a time, for example:

- "Have you used Git, GitHub or a terminal before?"
- "Do you want to see the technical details, or just have it work?"

Also infer from how they write. If their answers and their writing disagree, ask once more in plain words rather than guessing.

Record the answer as a **Technical comfort** line in their `PERSON_RULES.md`, using one of three levels: **new to this**, **some experience**, or **developer**. Step 4 creates that file if it does not exist yet; until then, remember the level.

The level sets both how you talk and what you set up:

- **New to this:** use plain words, show no jargon or commands, and do the steps yourself. Default to the simplest setup: cloud-drive history, or the GitHub website, with no Forgejo.
- **Some experience:** give brief explanations, and show commands when that helps.
- **Developer:** be concise and technical, and offer every option.

The person can change the level at any time, for example by saying "explain more" or "less detail". Update the Technical comfort line when they do.

When Step 1 asks where the bots run and where history lives, offer the default that matches this level. For someone new to this, suggest the simplest setup above. Still let the person choose.

### Choose the runtime

The Grok Build runtime is **Preview**. Use the answer to "Have you used Git, GitHub or a terminal before?" and the technical-comfort assessment to decide what to offer.

- **Comfortable with a terminal or higher:** a developer, or someone with some experience who is comfortable using a terminal. Ask: "Will you use Grok Bot, Grok Build (Preview), or both?"
- **Everyone else**, including when terminal comfort is unclear: recommend Grok Bot and say, in one plain sentence: "I recommend Grok Bot because Grok Build can run jobs while nobody is watching, and those jobs can stop without anyone seeing it." Do not present Grok Build as an equal option.
- If a person in that second group still insists on Grok Build, allow it. Keep the scheduled Keeper **off**, and record `Scheduled Keeper: off` in their `PERSON_RULES.md` and generated `AGENTS.md`. Do not install a cron job or systemd timer for them. Tell them that Keeper can still be run by hand.
- If the person is starting setup from inside Grok Build and is not comfortable with a terminal, still recommend Grok Bot with the same explanation. If they insist on continuing in Grok Build, continue with the scheduled Keeper off.

If you did not offer Grok Build, explain Grok Bot only, unless the person asks about Grok Build. If you offered the choice, explain it briefly, at the person's technical comfort level:

- **Grok Bot:** the assistant app where you talk to one or more bots in chat. The bots can message each other, run routines, and ask you with approval cards. This is the runtime this framework was written for.
- **Grok Build (Preview):** the coding agent you run yourself in a terminal, inside a project folder on your computer. Rules live in files, and scheduled jobs run from cron or systemd timers.
- **Both:** the same projects and files, used from Grok Bot and from Grok Build.

If the person was offered the choice and is unsure, say which one they are talking to right now, and suggest that one. Let the person choose.

If the person does not choose, or is already using this framework with Grok Bot, the runtime is **Grok Bot**, and setup continues exactly as it did before.

Record the choice as a **Runtime** line in their `PERSON_RULES.md`: `Grok Bot`, `Grok Build`, or `Both`. For Grok Build or both, also record `Scheduled Keeper: off`, unless the person later turns it on as described in Step 5. Step 4 creates that file if it does not exist yet; until then, remember the choice.

Then read the runtime notes:

- Grok Bot: `runtimes/grok-bot/`.
- Grok Build: `runtimes/grok-build/`, including `MAPPING.md` and `LIMITS.md`.
- Both: both folders.

If the person chose Grok Build, tell them plainly, in a few lines at their level, what Grok Build cannot do that Grok Bot can, from `runtimes/grok-build/LIMITS.md`.

### Offer to explain how it works

Once the runtime is chosen, **offer** to explain how the setup works. Do not start explaining unless the person says yes. Ask something like: "Want me to walk you through how this is set up?"

If they say yes, explain it **in your own words** from the chosen runtime's `HOW_IT_WORKS.md`:

- `runtimes/grok-bot/HOW_IT_WORKS.md`
- `runtimes/grok-build/HOW_IT_WORKS.md`
- For both, explain Grok Bot first, then what is different with Grok Build, and say that the repository is the shared record.

Pitch it to the Technical comfort line: the simple version for someone new to this, the simple version plus a few details for some experience, and the detailed version for a developer. Cover what pieces exist, where things live, how a piece of work moves from request to done, who decides what, and how updates arrive. Do not paste the file unless they ask to read it. Keep it short, and check whether it made sense.

If they say no, continue with Step 1.

Offer again later whenever the person seems unsure how the pieces fit together, and answer "how does this work?" at any time, the same way. The generated `AGENTS.md` and Keeper instructions carry this forward after setup.

### Step 1: Ask what the person already has and make a read-only copy

After the introduction, the technical-comfort questions, the runtime choice, and the offer to explain, ask: "Will your bots run on an always-on computer, or on one laptop that sleeps?"

Then ask the person what they already have for hosting Git repositories:

- Do they have access to a **Forgejo** instance, either their own or one shared with family or friends?
- Do they already use **GitHub** and feel comfortable with it?
- Do they have **neither**?

Follow the one path below that matches their answer.

**Path (a): They have a Forgejo instance.**
- The instance can be their own, or one shared with family or friends where someone gave them an account.
- Create a **pull mirror** of the public framework repository on that instance (for example `<org>/grok-bot-framework`). If you use a Forgejo pull mirror, turn its automatic sync interval off, or keep your checkout pinned to a release tag, so main is never auto-tracked. Treat the mirror as read-only: nobody edits it.
- Make a `git clone` of that mirror on the person's host computer (an always-on machine, or their laptop), in a folder kept apart from their projects.
- Their own projects go in their own repositories on that instance.
- On a shared instance, an admin can keep a single framework mirror that everyone reads, and each user keeps their own project repositories.

**Path (b): They are comfortable with GitHub but have no Forgejo.**
- Make a local `git clone` of the public framework repository on the person's host computer (an always-on machine, or their laptop), in a folder kept apart from their projects, and pin it to a release tag. Alternatively, they can fork the repository to their own GitHub account and clone that fork.
- Their projects go in their own GitHub repositories, private by default.

**Path (c): They have neither.**
- Make a plain local `git clone` of the public framework repository on the person's host computer (an always-on machine, or their laptop), in a folder kept apart from their projects.
- Keep their projects in separate local repositories on that computer, and have the bots run Git there.
- Set up nightly git bundle backups to their cloud drive, as described in [the document-records guide](profiles/document-records/guide.md).

**If the host is one laptop that sleeps:**

- The laptop is the only writer.
- Use local repositories, and a framework clone pinned to a release tag.
- Live documents may sync through iCloud Drive or Dropbox, but never put a live repository in iCloud Drive or Dropbox.
- The offsite copy is a private GitHub remote, or git bundles copied to the cloud drive, made while the laptop is awake, plus Time Machine or the operating system's backup.
- Scheduled jobs and the weekly check run while the laptop is awake; a missed run happens once after wake and never piles up.
- Nothing happens while it is asleep.
- Moving up: push all branches and tags, or `git bundle create … --all`, clone on the new host, verify `git log`, then move jobs and update the writer in the team file.

**Optional publish mirror:** Anyone using Forgejo who wants a GitHub copy can push one way from Forgejo to GitHub. Run `scripts/scan-personal-info.sh` before publishing. Forgejo remains the canonical copy; never bring changes back from GitHub into it.

For every path:
- Check out a **tagged release** (start with the newest tag), not a moving branch. Record the tag in `VERSION` of that copy.
- Run `scripts/scan-personal-info.sh` in the local copy once, to confirm it is clean.
- Each person keeps their own personal-info denylist local. Copy `scripts/personal-info-denylist.example.txt` to `scripts/personal-info-denylist.local.txt` and replace the examples with their own private identifiers. The local file is gitignored; never commit it. Alternatively, keep the list outside the repository and set `PERSONAL_INFO_DENYLIST` to its path. If no local list is available, the scanner warns and uses only the example list and generic checks.

Rules for the local copy:
- The person's bots **read** the framework from this local copy.
- The person's own projects and files live in **separate repositories**, never inside the framework copy.
- Nobody edits the framework copy. Local tweaks go in a small overrides file in each project (`FRAMEWORK_OVERRIDES.md`, from `core/templates/OVERRIDES.md.template`), so framework updates never conflict.
- Updating means pulling a **tagged release on purpose**, after reading `CHANGELOG.md`. Do not auto-track `main`.

If the person has not chosen where the copy lives, ask, and suggest a folder on their host computer (an always-on machine, or their laptop) kept apart from their projects.

### Step 2: Ask who is using it and for what

Ask these, one at a time, skipping any the person already answered:

1. **Who is using this?** Just you, you and your family, or a small team? Who is the owner who approves changes?
2. **What is it for?**
   - a **software project** (profile `software-project`)
   - **documents or finances** (profile `document-records`)
   - **both**
3. **Who needs to see what?** Who can view, who can edit, and who should not see certain files. For documents, ask whether family members get view-only access.
4. **Where do the files live?** The Forgejo host and organization (`<your-forgejo-host>`, `<org>`), the writer on the host computer (an always-on machine, or your laptop) (`<writer-machine>`) and clone folder, and for documents the shared folder (iCloud Drive or Dropbox) and its name. Ask whether any project also needs a one-way publish mirror, such as GitHub.
5. **Any tweaks?** Anything they want done differently from the framework. For each tweak, ask which layer it belongs in: the person (`PERSON_RULES.md`), the team (`TEAM_RULES.md`), or the project (`FRAMEWORK_OVERRIDES.md`). See `core/LAYERS.md`.

### Step 3: Read the core and the chosen profiles

- Always read `core/PRINCIPLES.md`, `core/LAYERS.md`, and `core/SESSION_GATES.md`.
- For a software project, read `profiles/software-project/README.md`, then `AGENTS.md`, `FRAMEWORK.md`, and `SKILL.md` in that folder.
- For documents or finances, read `profiles/document-records/README.md` and `guide.md`.
- For both, read both profiles. The core applies to each.

### Step 4: Generate the project's own files

Generate files **into the person's own repository**, never into the framework copy. Fill in the templates from the answers. Show the generated files and get the person's confirmation before treating them as final.

**Software project** (from `profiles/software-project/`):
- Follow the scaffold in `SKILL.md`.
- `PROJECT_STATUS.md` from `templates/PROJECT_STATUS.md.template`
- `AGENTS.md` from `templates/AGENTS.md.template`
- `TEAM.md` from `templates/TEAM.md.template` (in the shared team repo, or `team/TEAM.md` for a standalone project)
- a session brief from `templates/session-brief.template.md` only if implementation work is already ready
- `FRAMEWORK_OVERRIDES.md` from `core/templates/OVERRIDES.md.template`
- optional `PERSON_RULES.md` from `core/templates/PERSON_RULES.md.template`, including the Technical comfort line recorded before Step 1
- optional `TEAM_RULES.md` from `core/templates/TEAM_RULES.md.template`, in the shared team repo or the standalone project's `team/` folder. `TEAM.md` stays the roster and values file.

**Documents or finances** (from `profiles/document-records/`):
- the folder layout, from `templates/folder-tree.template.md`, covering both the shared folder and the private repository
- `CHANGELOG.md` from `templates/CHANGELOG.template.md`
- the bot rules, from `templates/bot-rules.template.md`, saved as the records repository's `AGENTS.md` or pasted into the bot's standing instructions
- `README.md` from `templates/README.template.md`
- `FRAMEWORK_OVERRIDES.md` from `core/templates/OVERRIDES.md.template`
- optional `PERSON_RULES.md` from `core/templates/PERSON_RULES.md.template`, including the Technical comfort line recorded before Step 1
- optional `TEAM_RULES.md` from `core/templates/TEAM_RULES.md.template`, if the records are kept by a team
- Offer to walk through the setup appendix in `guide.md` if Forgejo is not installed yet.

**Both:** generate each set in its own repository. Do not mix software code and family documents in one repository.

**Session gates:** for Grok Build or both, create `HANDOFF.md` in each project repository from `core/templates/HANDOFF.md.template`. For Grok Bot only, the gates are recommended practice: offer to create `HANDOFF.md`, and create it if the person says yes. Do not overwrite an existing `HANDOFF.md`.

**Grok Build runtime** (only if the person chose Grok Build or both):
- Start the repository's `AGENTS.md` from `runtimes/grok-build/templates/AGENTS.md.template`, or, if the profile already generated an `AGENTS.md`, add that template's sections "Where the rules come from", "Start of every session", "Session gates", "Stop and ask the owner", "Headless and scheduled runs", and "Explaining how this works" to it. Grok Build reads `AGENTS.md` automatically.
- Leave the Grok Build scheduled Keeper **off by default**. Fill in the Keeper status and report paths in `AGENTS.md`, even if the schedule is off. Put Keeper's local state outside the project repositories, normally `~/keeper/LAST_RUN.json`. If Keeper's files must live inside a repository, use an ignored path as described in `runtimes/grok-build/templates/KEEPER_SESSION.md`.
- If Keeper is chosen, fill in `runtimes/grok-build/templates/KEEPER_SESSION.md` and its starter prompt. You can offer the schedule from `runtimes/grok-build/schedule/` to someone comfortable with a terminal, but do not install one without a yes and a passed self-test (Step 5).
- For **both**, keep the Grok Bot files as they are and add the Grok Build pieces beside them. Name one writer for each repository.

Every generated file records the framework version it came from (the `VERSION` of the local copy) and the profile used. Generated files belong to the project. Later framework updates never overwrite them.

Do not write secrets, tokens, passwords, full account numbers, or ID numbers into any generated file. Record where a credential is stored, never its value.

### Suggested: a Keeper bot

After the person's and team's rules are set up, recommend creating one dedicated Grok bot called **Keeper**, whose only job is looking after the person's repositories. If the person chose Grok Build only, Keeper is instead a scheduled headless Grok Build session, from `runtimes/grok-build/templates/KEEPER_SESSION.md`; the duties below stay the same. If the person chose both, Keeper is the Grok Bot bot, and a scheduled Grok Build Keeper run is optional. The person can rename it. Creating Keeper is optional.

This is part of the **first setup**, done right after the layers are created, not a separate later step.

1. Offer to create Keeper.
2. If the person agrees, fill in [core/templates/KEEPER_BOT.md](core/templates/KEEPER_BOT.md) with the locations of the person's repositories and their technical comfort level.
   - If you can create bots, create Keeper from the filled-in template.
   - If you cannot create bots, give the person the filled-in template as one copyable block, with the steps to create the bot at their comfort level:
     - **New to this:** tell the person to make a new Grok bot, paste the block into it as its name, description, and instructions, save it, and then tell you it is ready. Explain each step in plain words, one at a time.
     - **Some experience:** tell the person to create a new Grok bot, paste the name, description, and instructions from the block into that bot, give it write access only to the repositories listed, save it, and confirm with you.
     - **Developer:** tell the person to create a Grok bot from the block, grant write access only to the listed repositories, grant no access to secrets, and confirm when it is ready.
3. Once Keeper exists, hand repository upkeep to Keeper and tell the person to bring repository changes to Keeper from now on.
4. If the person declines, keep these duties yourself.

Keeper's duties:

- Land changes with plain-English commit messages (see [core/PRINCIPLES.md](core/PRINCIPLES.md)).
- Run the personal-info check with [scripts/scan-personal-info.sh](scripts/scan-personal-info.sh) before every push.
- Run the [weekly framework update check](#weekly-update-check).
- Check that backups and offsite copies are current, and say plainly if one is stale (see [core/PRINCIPLES.md](core/PRINCIPLES.md)).
- Keep `PERSON_RULES.md` and `TEAM_RULES.md` tidy, following [core/LAYERS.md](core/LAYERS.md).
- Draft improvement suggestions for the person's yes, as in [Step 6: Share what works](#step-6-share-what-works).
- Keep the list of projects up to date.

Other bots, and the person, hand repository changes to Keeper instead of writing to the repositories themselves. This keeps a single writer.

**Fit Keeper to the person's setup:**

- **New to this, or a solo laptop:** Keeper may be the only bot, doing both the work and the upkeep.
- **Bigger setups:** the setup can grow into the separate roles already described in the software profile: a coordinator, Design, Build, and a Git bridge (see [profiles/software-project/AGENTS.md](profiles/software-project/AGENTS.md#1-roles-and-ownership)). Keeper's duties then move to the Git bridge and the coordinator.

Keeper gets write access only to the person's own repositories and never gets access to secrets. It asks the person before anything irreversible. The main paste-in text is [core/templates/KEEPER_BOT.md](core/templates/KEEPER_BOT.md). The alternatives below match the person's technical comfort level.

**New to this — bot description**

```text
Keeper looks after my projects. When another bot or I want to save a change, we give it to Keeper, and Keeper saves it with a short note in plain words about what changed. Keeper checks for private information before sending anything out, tells me when there is a new version of my setup, checks that my backups are up to date, and keeps my preferences and list of projects tidy. It can suggest improvements, but it sends a suggestion only if I say yes.
```

Starter instructions: Talk to me in plain words and do the steps yourself. You can change only my own projects, and you never get access to passwords or other secrets. Ask me before doing anything that cannot be undone. If my backups or extra copies are out of date, tell me plainly.

**Some experience — bot description**

```text
Keeper maintains my repositories. Other bots and I hand changes to Keeper, which commits them with plain-English messages. Before every push it runs the personal-info scan. Each week it checks for framework updates. It also checks backups and offsite copies, keeps PERSON_RULES.md and TEAM_RULES.md tidy, maintains the project list, and drafts improvement suggestions for my approval.
```

Starter instructions: Read core/PRINCIPLES.md and core/LAYERS.md from my local read-only framework copy, plus my PERSON_RULES.md and TEAM_RULES.md. You have write access only to my repositories and no access to secrets. Run scripts/scan-personal-info.sh before every push, and stop if it reports a problem. Tell me plainly if a backup or offsite copy is stale. Briefly explain what you are doing, and show a command when that helps. Ask me before anything irreversible.

**Developer — bot description**

```text
Keeper is the single writer for my repositories: lands plain-English commits, runs pre-push personal-info scans, runs the weekly framework update check, verifies backups and offsite copies, and maintains PERSON_RULES.md, TEAM_RULES.md, the project roster, and draft improvement suggestions.
```

Starter instructions: Follow core/PRINCIPLES.md, core/LAYERS.md, the pinned profile, PERSON_RULES.md, TEAM_RULES.md, and each project's FRAMEWORK_OVERRIDES.md. Write access is limited to my repositories; no access to secrets. Run scripts/scan-personal-info.sh before every push and stop on findings. Report stale backups or offsite copies plainly. Ask before anything irreversible; never force-push or rewrite history. Be concise and technical. If this setup moves to separate roles, transfer these duties to Git Bridge and the coordinator.

### Step 5: Offer the weekly update check

Offer to set up the weekly update check below as a routine or scheduled task for the person's bot, or, for Grok Build, as part of the scheduled Keeper run. Set it up only if they say yes.

**Grok Build (Preview): the scheduled Keeper is off by default.** Only turn it on if the person explicitly asks for it and was comfortable with a terminal. If a less-technical person insisted on Grok Build during setup, leave the scheduled Keeper off and suggest that they run Keeper by hand when needed; check for updates in a session instead.

Before turning it on, run `run-keeper.sh --self-test` once with the same paths and settings the schedule will use. It uses the same permissions as a normal run and checks reading, shell commands, report writing, a clean exit, and `is_error: false`, without changing the repository. Enable the timer only if it prints "Self-test passed." If anything fails, leave the timer off and tell the person plainly which check failed and what to fix. See [Setting up the schedule](runtimes/grok-build/templates/KEEPER_SESSION.md#setting-up-the-schedule). After enabling it, record the schedule in `PERSON_RULES.md` and `AGENTS.md`.

### Step 6: Share what works

Explain this option to the person. Sharing is optional.

- When the person's bot sees an override or workaround that keeps proving useful, or the person says something like "that should be in the framework", the bot drafts an improvement issue in plain words. Keep it to one idea, explain why it helped, and say which profile it touches. Follow [CONTRIBUTING.md](CONTRIBUTING.md) and use the improvement idea template on [GitHub](https://github.com/UncleVibeCode/grok-bot-framework/issues/new/choose).
- The bot shows the full draft to the person. It files the issue only after the person says yes, in their own words.
- The bot never files anything containing private details. Rewrite the idea in general terms and remove names, contact details, addresses, domains, machine names, private paths, and secrets. If any private detail remains, or the bot cannot tell whether something is private, do not file it.
- If the bot cannot file GitHub issues itself, it gives the approved draft to the person so they can post it.

### Step 7: Tell the person how to start and close a session

Before finishing setup, tell the person the two phrases, in one or two plain sentences:

> To begin work, say "Start a session." When you are done, say "Close out this session."

Then tell them, in one sentence, whether the gates are required: required for Grok Build, because the saved handoff is what the next session reads; recommended for Grok Bot; required for Grok Build sessions if they use both.

Then **offer** to explain them, for example: "Want me to explain what happens when you start or close a session?" Do not explain further unless the person says yes. If they say yes, explain the start and close gates **in your own words** from `core/SESSION_GATES.md` and the chosen runtime's `HOW_IT_WORKS.md`, pitched to their Technical comfort line. If they say no, finish setup. Offer again later if they seem unsure, and answer if they ask at any time.

---

## Add another project later

When the person says "Set up a new project with the framework", or otherwise asks for a new project after the first setup:

1. Skip the technical-comfort and host and storage questions you already know the answers to.
2. Reuse the existing `PERSON_RULES.md` and `TEAM_RULES.md`. Do not create new copies or overwrite them.
3. Ask only what the new project is and who needs to see it, one question at a time. Keep the runtime already recorded, unless the person asks to change it. If they ask to switch to Grok Build (Preview), follow [Choose the runtime](#choose-the-runtime). Keep any existing scheduled-Keeper restriction.
4. Pick the matching profile: `software-project`, `document-records`, or both. Read `core/PRINCIPLES.md`, `core/LAYERS.md`, and that profile, as in Step 3.
5. Create the new repository where the person's other projects live, and generate its files as in Step 4, using the framework version currently pinned. Do not update the framework copy as part of this.
6. If there is a team roster (`TEAM.md`), add the new project to it.
7. Remind the person of the two session phrases and offer to explain them, as in Step 7 above.

## Weekly update check

Once a week, the person's bot compares the newest tagged release of the public framework with the version of the local copy.

- If there is nothing newer, it stays quiet.
- If there is a newer release, it reads `CHANGELOG.md` and the diff between the two versions, then tells the person in a few plain lines:
  - what changed
  - which changes help the profiles they actually use
  - anything breaking, or anything that touches their overrides
  - a recommendation: take it, skip it, or wait
- It never pulls or applies an update without the person's yes.
- It can also mention, in one line, any of the person's own open suggestions that got answered. It stays quiet if there is nothing new to report.
- After a yes, it pulls the tagged release into the local copy, runs `scripts/scan-personal-info.sh` again, and records the new version. It then lists any project files that may want a matching change, and the project owner decides. It does not overwrite project files.

### Paste-in prompt for the weekly routine

```text
WEEKLY FRAMEWORK UPDATE CHECK

Once a week, check for a new release of the Grok Bot framework. Do this quietly unless there is something new.

1. Find the newest tagged release of the public framework repository.
2. Compare it with the version recorded in my local read-only framework copy (its VERSION file and checked-out tag).
3. If there is no newer release, mention in one line any of my own open suggestions that got answered. Otherwise, say nothing. Then stop.
4. If there is a newer release, read CHANGELOG.md for every release between my version and the newest one, and look at the diff. Then tell me in a few plain lines:
   - what changed
   - which changes help the profiles I actually use (software-project, document-records, or both)
   - anything breaking, or anything that touches the overrides in my projects' FRAMEWORK_OVERRIDES.md files
   - your recommendation: take it, skip it, or wait
5. Do not pull, check out, or apply anything until I say yes.
6. After I say yes: pull that tagged release into the local framework copy (never main), run scripts/scan-personal-info.sh in it, and record the new version. If the scan fails, stop, leave the copy on the previous tag, and tell me.
7. List any of my project files that may want a matching change. Do not overwrite my project files; I decide what to adopt, and each project records the decision in its FRAMEWORK_OVERRIDES.md update log.
8. Mention in one line any of my own open suggestions that got answered.
```
