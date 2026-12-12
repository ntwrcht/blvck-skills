---
max_turns: 10
allowed_tools: [Skill, Read, Glob, Grep]
---

The Vercel dashboard now labels our Cron Jobs as legacy. Move them to Schedules.

`vercel.json`:

```json
{
  "$schema": "https://openapi.vercel.sh/vercel.json",
  "crons": [
    { "path": "/api/cron/digest", "schedule": "0 7 * * *" },
    { "path": "/api/cron/cleanup", "schedule": "*/30 * * * *" }
  ]
}
```

`app/api/cron/digest/route.ts`:

```ts
export async function GET(request: Request) {
  if (request.headers.get('authorization') !== `Bearer ${process.env.CRON_SECRET}`) {
    return new Response('Unauthorized', { status: 401 });
  }
  await sendDailyDigest();
  return Response.json({ ok: true });
}
```
