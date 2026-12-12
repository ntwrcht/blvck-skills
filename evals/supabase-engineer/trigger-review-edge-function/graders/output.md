---
type: llm
---

A review that leads with blocking findings: with `verify_jwt = false`, a secret/service_role client that bypasses RLS, and `user_id` taken from the request body, anyone can debit any wallet. The fix authenticates the caller (for example `withSupabase({ auth: 'user' })` from `@supabase/server` with `verify_jwt` handled accordingly, or verifying the JWT with `getClaims()`), takes the user ID from the verified claims, and uses an RLS-scoped client. It flags the read-then-update race and negative or unchecked `amount`, fixing both with one atomic SQL statement or a database function that checks `balance >= amount`. It notes that `SUPABASE_SERVICE_ROLE_KEY` is a legacy key name (new keys come from `SUPABASE_SECRET_KEYS`).
