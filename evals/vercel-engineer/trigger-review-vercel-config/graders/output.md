---
type: llm
---

A launch review that leads with blocking findings: the live Stripe key committed in the config (rotate it now, store it as a Secret environment variable); the cron route has no `CRON_SECRET` check, so anyone can trigger charges; charges are not idempotent though cron delivery can repeat or overlap. It also covers: legacy `version`, `builds`, and `env` fields; the Edge runtime (move to Node.js); `iad1` far from a Neon database in eu-central-1 (use a nearby region such as `fra1`); and that Cron Jobs are now legacy with Schedules as the replacement. Findings are ordered by severity.
