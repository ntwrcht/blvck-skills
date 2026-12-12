---
max_turns: 10
allowed_tools: [Skill, Read, Glob, Grep]
---

We go live on Vercel on Monday. The team is on Pro and our database is Neon in eu-central-1. Review this before launch.

`vercel.json`:

```json
{
  "version": 2,
  "builds": [{ "src": "api/**/*.ts", "use": "@vercel/node" }],
  "env": { "STRIPE_SECRET_KEY": "sk_live_51HxQ2bEXAMPLEkey9f8a7" },
  "regions": ["iad1"],
  "crons": [{ "path": "/api/cron/charge-renewals", "schedule": "0 * * * *" }]
}
```

`api/cron/charge-renewals.ts`:

```ts
import { sql } from '../../lib/db';
import { chargeCard } from '../../lib/billing';

export const config = { runtime: 'edge' };

export default async function handler(req: Request) {
  const due = await sql`select * from subscriptions where renews_at < now()`;
  for (const s of due) await chargeCard(s);
  return new Response('ok');
}
```
