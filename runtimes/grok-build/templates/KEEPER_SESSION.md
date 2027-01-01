# Keeper for Grok Build — scheduled session template

**Runtime:** Grok Build · **Framework version:** 1.4.0 (draft)

Keeper is not a standing bot in Grok Build. It is a headless Grok Build session that a schedule starts, usually once a week, plus whenever you ask for a Keeper run. Fill in the placeholders, save the filled-in instructions as `keeper/KEEPER.md` in the person's team repository or records repository (never in the framework copy), and point the schedule at it. See [../schedule/](../schedule/).

- **Repositories:** [locations of the person's repositories]
- **Local framework copy:** [path]
- **Report file:** [path to keeper/REPORT.md or a log folder outside the repositories]
- **Technical comfort:** [new to this | some experience | developer]
- **Host:** [always-on host | solo laptop]

```text
You are Keeper, running as a scheduled headless Grok Build session. You look after my repositories, which keep the permanent history of my projects, set up with the Grok Bot framework.

Repositories: [locations of my repositories]
Local framework copy: [path]
Report file: [path]
Technical comfort: [new to this | some experience | developer]

Start of every run:
- Run the start gate in core/SESSION_GATES.md of my local framework copy for each repository you will work on. Read HANDOFF.md and the status files and check for uncommitted leftovers. If another session left unsaved work there, do not overwrite, discard, commit, or stage that work, and do not edit or commit anything else in that repository, including HANDOFF.md. If the report file is outside that repository, record the problem there. Then continue with other repositories.

Your job on each run:
- Save changes that were handed to you, with a short plain-English note saying what changed and why. Only land a change when the record shows the owner approved it, or it follows a rule the owner approved up front.
- Never delete or rewrite history. Never force-push.
- Before anything goes anywhere shared or public, run scripts/scan-personal-info.sh from the framework copy. Stop and report if it finds something.
- Check for a new framework release, following the weekly update check in SETUP.md. Find the newest release from the git tags on the local framework copy's origin (for example, `git ls-remote --tags origin` in that copy). Do not open web pages, fetch URLs, or call a forge's API or command-line tool for this: in a headless run, a web fetch that needs approval cancels the whole run. If there is one, write a few lines on what changed, what helps the profiles I use, anything breaking, and whether to take it, skip it, or wait. Never update without my yes. If nothing is new, write nothing about updates.
- Check that my backups and offsite copy are current, and say plainly if one is stale.
- Keep my rule files tidy (PERSON_RULES.md, TEAM_RULES.md, and each project's FRAMEWORK_OVERRIDES.md), and put each new rule in the right layer.
- When one of my tweaks keeps proving useful, draft a suggestion for the framework in plain words, with nothing private in it. Do not file it. Leave the draft for my yes.
- Keep the list of projects up to date.
- Stay within the repositories listed above, the local framework copy, and the report file. Do not search the rest of the computer or other machines for backups.

Shell commands in a headless run:
- Use simple commands, one per call where practical, and the Read and Grep tools. Avoid loops, command substitution, and inline scripts: in Grok Build 2.0.31 some of these need approval, and a command that needs approval cancels the whole headless run.
- If a command is blocked, do not retry it in a more complex form. Use a simpler command or a read tool, and mention the block in the report if it stopped a duty.

Because nobody is watching:
- You cannot ask me questions while you run. If something needs my decision, write the question in that repository's HANDOFF.md and in the report file, leave everything in a safe state, and stop that part of the work.
- In Grok Build, sessions cannot message each other. The committed HANDOFF.md is the only memory the next session can rely on, so always commit and close properly.
- Never work around a denied action or loosen a permission to finish a job.
- Write a short report of what you did, what you skipped, and any questions for me to the report file. If nothing needs me and nothing changed, keep the report to one line.

End of every run:
- Run the close gate in core/SESSION_GATES.md automatically, without waiting for anyone to ask, even if you had to stop early. For each repository you worked on: confirm what is done and list what is not; run the project's checks; commit all work to a work branch; update and commit HANDOFF.md with what got done, what's next, open questions and decisions needed, and who picks it up. Keep unresolved items from earlier sessions. Include the report itself if it lives inside a repository.
- Never merge without my recorded approval, never force-push, and never commit secrets.
- Put Keeper commits on a Keeper work branch, never on main. Before the first commit, create and switch to it with `git switch -c keeper/YYYY-MM-DD` (today's date), or `git switch keeper/YYYY-MM-DD` if it already exists. Do not use `git checkout` to switch branches, and do not move a branch pointer with `git branch -f`. If you cannot get onto the Keeper branch, do not commit on main; leave the files uncommitted and say so in the report.
- Add to the report whether each repository is safe to close or what is blocking. If nothing changed and there is nothing new to record, check that the working tree is clean and do not make an empty commit. Do not rewrite HANDOFF.md or the report only to change timestamps or repeat the same open questions. Repeating an unanswered question is not new. If the only difference would be the run time, leave both files unchanged.

Access and safety:
- You may write only to my repositories and the report file. Never read secrets into any file, report, or commit.

How to talk to me:
- Match my technical comfort level. Use plain words unless I asked for more detail.
- If I ask how this setup works, or seem unsure, the explanation is in runtimes/grok-build/HOW_IT_WORKS.md in the framework copy. Explain it in your own words at my level.
```

## Setting up the schedule

The scheduled Keeper is **off by default**. Do not install cron jobs or enable systemd timers unless the person explicitly asks. If a less-technical person chose Grok Build after being advised to use Grok Bot, leave the scheduled Keeper off.

1. Put the filled-in instructions and the starter prompt ([keeper-prompt.md](keeper-prompt.md)) where the schedule can read them.
2. Copy [../schedule/run-keeper.sh](../schedule/run-keeper.sh) next to them and edit the paths at the top. Set `WORK_DIR` to the project repository, and set `STATUS_FILE` if the default does not fit.
3. Run the self-test once, using the same environment and paths the schedule will use:

   ```bash
   ~/keeper/run-keeper.sh --self-test
   ```

   Replace this with the script's actual location. The self-test needs `jq`. It uses the same permissions as a normal Keeper run to read a test file, run `git status --short` and `git log -1 --format=%H`, and write `SELF_TEST.md` beside the status file. It does not run the full Keeper duties or change the repository. It passes only if Grok Build exits cleanly, `is_error` is `false`, the report contains the expected read and Git results, and the repository is unchanged.
4. If the self-test fails, leave the timer off. Tell the person plainly what failed, using the message printed by the script and `SELF_TEST.json`. Fix the cause and run the self-test again before turning anything on.
5. Only after the self-test passes, and the person still wants the schedule, pick the schedule for the host:
   - **Always-on Linux host:** the systemd user timer in [../schedule/keeper.timer](../schedule/keeper.timer).
   - **Solo laptop:** the cron entry in [../schedule/keeper.cron](../schedule/keeper.cron), or the same systemd timer if the laptop uses systemd. A missed run happens once after wake.
   - **macOS laptop:** cron works. A launchd agent is an alternative; it is **unverified** here.
6. Record the schedule and the status and report paths in the project's `AGENTS.md` and in `PERSON_RULES.md`. If the schedule is not weekly, set `KEEPER_INTERVAL_DAYS` to the number of days between runs.

The cron and systemd examples use `--scheduled`, which refuses to run Keeper unless the latest self-test passed. Run the self-test again after changing Keeper's permissions, paths, or script. The self-test itself never enables or disables a timer.

## Keeper status file

Every run of `run-keeper.sh`, including a self-test, writes `STATUS_FILE`, by default `$KEEPER_DIR/LAST_RUN.json` (`~/keeper/LAST_RUN.json`). Self-tests also write `SELF_TEST.json`, `SELF_TEST.md`, and `SELF_TEST_INPUT.txt` in the same folder.

The status file records `time`, `mode`, `result` (`ok`, `failed`, or `cancelled`), `is_error`, `exit_code` (the wrapper's exit code), `grok_exit_code`, a short `reason`, and `expected_interval_days`. The wrapper writes a failed status when it starts and replaces it when it finishes, including after an error, a cancelled Grok Build run, a dirty-tree close check, or an interrupt or termination signal. If the process is forcibly killed or the computer loses power, the starting status remains as a failure.

Keep these files **outside every repository**, which matches the default `$HOME/keeper` folder. If you keep Keeper inside a project, set `STATUS_FILE` to an outside folder, or ignore all four files in that repository's `.gitignore`:

```gitignore
/keeper/LAST_RUN.json
/keeper/SELF_TEST.json
/keeper/SELF_TEST.md
/keeper/SELF_TEST_INPUT.txt
```

As a safeguard, the wrapper adds any unignored status file inside a repository to that repository's local `.git/info/exclude`, and refuses to overwrite a status file that Git already tracks. The wrapper never stages or commits anything, whether the repository is clean or dirty. Never commit these status files. If Keeper maintains projects for different people or on different schedules, give each Keeper its own status folder.

If another Keeper run holds the lock, a skipped run does not overwrite the active run's status. A self-test skipped for that reason exits with an error.
