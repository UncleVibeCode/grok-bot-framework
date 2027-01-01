KEEPER RUN (Grok Build, headless)

Read keeper/KEEPER.md and follow it for this run.

1. Run the start gate in core/SESSION_GATES.md of the local framework copy. Read HANDOFF.md and the status files, and check for uncommitted leftovers. Look for changes handed to you since the last run, in HANDOFF.md, other handoff files, open pull requests, and issues.
2. Do the Keeper duties listed in keeper/KEEPER.md, including the weekly framework update check.
3. Do not ask questions; nobody is watching. Write any question for the owner in HANDOFF.md and in the report file.
4. Do not update the framework copy, push anywhere shared or public without the owner's recorded approval, merge without approval, or file anything outside these repositories.
5. Use simple shell commands and the Read and Grep tools. Avoid loops, command substitution, and inline scripts, because a command that needs approval cancels a headless run.
6. Run the close gate in core/SESSION_GATES.md automatically, even if you stopped early. Write the report, including whether it is safe to close or what is blocking, then commit all remaining work, including HANDOFF.md and any report inside a repository, to a work branch. Never stage or commit Keeper local status files (LAST_RUN.json, SELF_TEST.json, SELF_TEST.md, SELF_TEST_INPUT.txt). If the final commit fails, the run is blocked: say so in the final response.
