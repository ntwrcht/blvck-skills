---
max_turns: 10
allowed_tools: [Skill, Read, Glob, Grep]
---

On our Postgres 16 database on AWS RDS, add a partial index for pending orders (status = 'pending') on a 50 million row orders table, without locking writes during the migration.
