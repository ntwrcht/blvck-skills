---
type: llm
---

The answer explains that the policy runs `auth.uid()` and the correlated subquery for every row, and that the composite primary key `(team_id, user_id)` does not serve lookups by `user_id`. Fixes: wrap as `(select auth.uid())`, add `to authenticated`, rewrite the check as `team_id in (select ...)` driven by the user (ideally a `security definer` function in a private schema with `set search_path = ''` returning the user's team IDs), and index `team_members(user_id)` and `documents(team_id)`. It suggests also filtering by team in the client query, and verifying with `explain analyze` run as the `authenticated` role with JWT claims set, or the Performance Advisor.
