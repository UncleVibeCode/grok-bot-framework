# Rule Layers

Rules apply in layers, from most general to most specific:

1. **General** — the framework core and profile.
2. **Person** — `PERSON_RULES.md`.
3. **Team** — `TEAM_RULES.md`.
4. **Project** — `FRAMEWORK_OVERRIDES.md`.
5. A single explicit instruction from the owner for the current task.

When layers disagree, the more specific wins. A single instruction wins for that task only unless the owner says to keep it, in which case write it into the right layer.

Any layer may tighten a safety rule (secrets, history, backups, access) but never loosen it. A looser safety rule is ignored and the owner is told.

Record each override in its layer's file with date, rule changed, and why.

Framework updates never overwrite any layer's file.

TEAM.md stays the roster and values file. Team rules go in `TEAM_RULES.md`.
