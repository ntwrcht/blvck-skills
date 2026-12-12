---
max_turns: 10
allowed_tools: [Skill, Read, Glob, Grep]
---

Write a Supabase RLS policy for the orders table so a signed-in user can only read and insert their own orders. The table has a user_id uuid column.
