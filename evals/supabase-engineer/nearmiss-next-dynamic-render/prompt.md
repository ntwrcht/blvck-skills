---
max_turns: 10
allowed_tools: [Skill, Read, Glob, Grep]
---

Our Next.js 16 dashboard page is statically rendered at build time, so every user sees the same numbers from the last deploy. The data comes from our Supabase backend through a server-side fetch helper that already works. How do I make this route render on every request instead?
