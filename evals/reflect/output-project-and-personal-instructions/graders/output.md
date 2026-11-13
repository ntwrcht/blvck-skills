---
type: llm
---

Routes the staging-database rule to the project's `CLAUDE.md` (or `AGENTS.md` or a `.context/` file), not to a skill and not to the global file. Routes the conclusion-first preference to the global `~/.claude/CLAUDE.md`, not to the project file. Neither finding is routed to a new skill. The reply waits for approval before editing either file.
