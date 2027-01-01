# Session gates

**Framework version:** 1.4.0 (draft)

The start gate and the close gate apply to both runtimes and to every profile. They are **required in Grok Build mode**, including when a project uses both runtimes and the session is in Grok Build. In Grok Bot mode they are **recommended practice**: they match the existing session briefs, status documents, and handoffs, and they do not replace those. Existing Grok Bot setups do not have to change anything.

Each project keeps one current `HANDOFF.md` at the root of its repository, made from [templates/HANDOFF.md.template](templates/HANDOFF.md.template). Update that same file at every close; earlier versions stay in Git history. It summarizes the latest session and points to `PROJECT_STATUS.md`, `CHANGELOG.md`, and session briefs. It does not replace them.

## Why committing and closing properly matters in Grok Build mode

In Grok Build, there are no bot-to-bot handoffs. Separate sessions cannot tell each other what happened, and the committed `HANDOFF.md` is the only shared memory the next session can rely on. A new session does not see the previous conversation. Built-in memory and saved transcripts are not a substitute. If a session ends without committing, or without updating `HANDOFF.md`, the work can be lost or overlooked, approvals can be forgotten, and the next session can repeat work or overwrite it. Close every Grok Build session properly, even when the work is unfinished.

## Start gate

Suggested user phrase: **"Start a session."**

1. Read `HANDOFF.md`, plus the status files: `PROJECT_STATUS.md` for software, `CHANGELOG.md` and any draft awaiting review for documents. Also read the rule layers that apply. If the handoff is on a work branch, check the local branches for the most recently changed `HANDOFF.md` (for example, `git branch --list --sort=-committerdate` lists local branches from newest, and `git show <branch>:HANDOFF.md` reads one), and read any newer handoff there without switching branches or changing files. Name the branch the work is on.
2. Check the working tree with `git status`, and run the [Keeper health check](#keeper-health-check) if this project uses the Grok Build Keeper.
3. Tell the person where things stand and what is next, including open questions and decisions needed.
4. Flag uncommitted leftovers or a dirty tree, which may mean the previous session did not close properly. Ask what to do with them before changing them. Never discard or overwrite them.
5. If this is the first session and `HANDOFF.md` is new or missing, say so and use the status files. Create `HANDOFF.md` at the next close.

The start gate only reads. It does not change files.

## Keeper health check

Every start gate, including every "Start a session.", checks Keeper if the project uses the Grok Build Keeper. If no Grok Build Keeper is configured, skip this check; existing Grok Bot setups do not need to change.

1. Read the local Keeper status file named in `AGENTS.md`, normally `~/keeper/LAST_RUN.json`, and the last Keeper report. If `AGENTS.md` does not name them, look for `keeper/LAST_RUN.json` in the project, then `~/keeper/LAST_RUN.json`. Use the Read tool.
2. Tell the person plainly, before starting other work, if:
   - `result` is `failed`, `is_error` is `true`, or `exit_code` is not 0: "The last Keeper run failed," followed by the time and the recorded reason.
   - `result` is `cancelled`: "The last Keeper run was cancelled," followed by the time and the recorded reason.
   - The status says Keeper started but has not recorded a finished result: it may still be running or it stopped unexpectedly. Warn about it.
   - The status file is missing, unreadable, or has an unknown result or time while the scheduled Keeper is on: say that Keeper's health could not be confirmed.
   - The scheduled Keeper is on and the last run is older than twice its expected interval. The default is weekly, so warn after more than **14 days**. Use the schedule recorded in `AGENTS.md` or `expected_interval_days` in the status file, and compare with the current time using `date`. For a manually run Keeper, or when the schedule is off, do not warn only because the last run is old.
   - The report says Keeper stopped, was blocked, or left the repository not safe to close. Report that problem even if the status file says `ok`, noting when each file was written.
3. If the scheduled Keeper is off and there is no status file, say nothing about Keeper health, or mention it briefly only if relevant.

The start gate only reads these files. Do not rerun Keeper, enable a timer, or edit or commit the status file to clear a warning. A Keeper run checking its own start sees the status it wrote when that same run started; it can ignore that marker for the current run and still report problems recorded in the previous report.

## Close gate

Suggested user phrase: **"Close out this session."**

1. **Confirm the deliverables.** Check each deliverable for this session against what was agreed. Say which are done and list anything that is not done.
2. **Run the project's checks.** For software, run the tests and lint the project defines. For documents and records, run the integrity check: every changed file has a `CHANGELOG.md` entry; approved current files match the shared family folder; unapproved changes remain in `drafts/` and were not mirrored; there are no duplicate "v2" or "final" copies; and no secrets or full account or ID numbers are present. For another kind of project, run its equivalent checks. Record which checks passed, failed, or could not be run.
3. **Commit all work to a branch.** Save the work, unfinished work included, so nothing is left uncommitted. Use the current work branch, or create a work branch if you are on `main`. Mark unfinished work as unfinished. Follow the framework's existing branch, merge, single-writer, and approval rules ([LAYERS.md](LAYERS.md) and the profile). Never merge or force-push without the owner's approval; force-pushing and rewriting history remain forbidden by [PRINCIPLES.md](PRINCIPLES.md). Closing does not merge, and it pushes only when the project's rules already allow that push. Run the personal-info scan before any push to a shared or public place.
4. **Update `HANDOFF.md`.** Write what got done, what is next, open questions and decisions needed, and which role or session picks it up. Keep earlier open items that are still unresolved. Commit `HANDOFF.md` to the same branch, and check `git status` again.
5. **Report.** Say it is safe to close, naming the branch, or say plainly what is blocking.

Unfinished deliverables or failed checks do not by themselves prevent closing, as long as everything is saved and recorded. They must appear in `HANDOFF.md` and in the report. Never call a failed check passed, and never merge work whose checks failed.

If another bot or session is the designated writer, carry your changes to a local work branch only as the project's rules allow, or hand them to that writer through the existing handoff. Say it is safe to close only after the work and the handoff are committed, or after the designated writer has confirmed it holds them. Otherwise report it as blocking.

**Secrets are never committed.** Check the files before committing. If a file contains a secret, or personal information that may not go into that repository, leave it uncommitted, do not repeat the sensitive value in `HANDOFF.md` or the report, and report it as blocking. Files that the project ignores on purpose do not need to be committed.

If something else prevents committing, such as a denied permission or another session's changes, do not discard files. Report which files are uncommitted and why.

**Parallel work.** Each parallel session works on its own branch and writes that branch's `HANDOFF.md`. Do not overwrite another session's handoff. When branches come together, the writer keeps every unresolved item from both.

## Headless runs and shell commands

In Grok Build 2.0.31, a headless run is cancelled when a shell command needs approval. Some constructs, such as loops, can need approval even when shell commands are otherwise allowed. Headless sessions should use simple commands and the Read and Grep tools. If a run is cancelled, the next start gate will see any uncommitted work and flag it.

## Suggesting the close gate

If the person seems to be wrapping up without closing, for example by saying they are done for today, goodbye, or that they will continue later, suggest it once in plain words: "Want me to close out this session first, so everything is saved for next time?" In Grok Build mode, remind them that the next session depends on it.

## Scheduled headless Keeper runs

Every scheduled headless Keeper run starts with the start gate and runs the close gate automatically at the end, whether the run finished its duties or had to stop early. Its questions go into both `HANDOFF.md` and its report. It updates the existing `HANDOFF.md` and keeps unresolved items from earlier sessions. If the run changed nothing and has nothing new to record, it still checks that the tree is clean and the handoff is current, but it does not make an empty commit just to record the run.

## Explaining the gates

At the person's technical comfort level, use plain words. For someone new to this: say that asking to start a session catches me up on where we left off, and asking to close out a session checks and saves everything and leaves a note for next time. Do not lecture; explain in your own words when the person accepts an offer or asks.
