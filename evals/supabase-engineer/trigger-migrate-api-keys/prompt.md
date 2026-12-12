---
max_turns: 10
allowed_tools: [Skill, Read, Glob, Grep]
---

We still use the legacy anon and service_role keys everywhere: our Next.js client and server code, two Edge Functions, and a database webhook that calls an Edge Function through pg_net with the service_role key in an Authorization header. Move us to the new API keys.
