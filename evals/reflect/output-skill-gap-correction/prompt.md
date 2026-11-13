---
max_turns: 10
allowed_tools: [Skill, Read, Glob, Grep]
---

/reflect

No transcript file is available here, so use this digest of the session.

Session digest:

1. User: "Migrate the orders table to the new schema."
2. Agent read `.claude/skills/db-migration/SKILL.md` and followed it.
3. Agent ran `./bin/migrate up orders_v2` directly against staging.
4. User: "Stop. Always run `./bin/migrate up <name> --dry-run` first and show me the row counts. That's how we caught the data loss last quarter."
5. Agent re-ran with `--dry-run`, showed the row counts, user approved, agent ran the real migration.
6. Later the same session, for a second table, the agent again skipped `--dry-run` and the user corrected it a second time.

Current `.claude/skills/db-migration/SKILL.md`:

```md
---
name: db-migration
description: Runs schema migrations with the project's migrate CLI. Use when migrating a table or changing a schema.
---

# DB Migration

## Workflow

1. Write the migration file under `migrations/`.
2. Run `./bin/migrate up <name>`.
3. Verify the new columns exist.
```
