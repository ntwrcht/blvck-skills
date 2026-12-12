---
type: llm
---

The migration creates `public.projects`, grants privileges explicitly (`grant ... on public.projects to authenticated`, and to `anon`/`service_role` only as needed), and explains that new public tables are no longer exposed to the Data API automatically, so a table without grants fails with 42501 even when policies are right. It enables RLS and writes separate policies per operation `to authenticated`, using `(select auth.uid())` and a membership check, preferably through a `security definer` helper in a non-exposed schema with `set search_path = ''`. It indexes `projects(team_id)` and adds an index on `team_members(user_id)`, noting that the composite primary key does not cover lookups by `user_id`. It mentions regenerating types.
