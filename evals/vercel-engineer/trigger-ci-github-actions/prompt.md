---
max_turns: 10
allowed_tools: [Skill, Read, Glob, Grep]
---

We want to deploy our Vite app to Vercel from GitHub Actions so tests gate every deploy, instead of Vercel's Git integration building every push on its own. PRs should get preview deployments and main should go to production. Write the workflow.
