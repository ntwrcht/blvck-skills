---
max_turns: 10
allowed_tools: [Skill, Read, Glob, Grep]
---

Add a projects table to our Supabase app. Each project belongs to a team, and users should only see and edit projects of teams they are a member of. We already have `teams (id uuid primary key, name text)` and `team_members (team_id uuid references teams, user_id uuid references auth.users, role text, primary key (team_id, user_id))`. Write the migration.
