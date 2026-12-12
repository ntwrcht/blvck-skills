---
type: llm
---

The answer gives ordered migration steps: create the publishable and secret keys in the dashboard; switch client code to the publishable key and server code to the secret key; update Edge Functions to read `SUPABASE_PUBLISHABLE_KEYS` / `SUPABASE_SECRET_KEYS` (or use `withSupabase`) and review their `verify_jwt` settings; change the pg_net webhook to send the secret key in the `apikey` header, read from Vault, because the new keys are not JWTs and do not belong in `Authorization: Bearer`. It says to confirm nothing still uses the legacy keys (there is no usage indicator), then deactivate them, which is reversible. It states that the legacy keys are deprecated with retirement in early 2027.
