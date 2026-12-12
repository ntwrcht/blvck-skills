---
max_turns: 10
allowed_tools: [Skill, Read, Glob, Grep]
---

Our /api/reports route on Vercel keeps dying at exactly 300 seconds when it builds the monthly PDF for our biggest customers. We're on the Pro plan, it's a Next.js App Router route handler on Node. Someone on the team suggested switching it to the edge runtime so it runs faster. What should we do?
