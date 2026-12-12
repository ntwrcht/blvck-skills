---
max_turns: 10
allowed_tools: [Skill, Read, Glob, Grep]
---

Since we added this policy, listing documents takes about 4 seconds on a 200k-row table. Supabase, Postgres 17. `team_members` has primary key `(team_id, user_id)` and no other indexes. Why is it slow, and how do I fix it?

```sql
alter table documents enable row level security;

create policy "members read documents" on documents
for select using (
  auth.uid() in (
    select user_id from team_members where team_members.team_id = documents.team_id
  )
);
```
