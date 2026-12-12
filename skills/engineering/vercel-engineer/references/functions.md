# Functions

Checked 2026-12-12 against vercel.com/docs. Verify limits before relying on them (see `references/stack-facts.md`).

## Fluid Compute

On by default for projects created since 2025-04-23; older projects opt in with `"fluid": true` or in the dashboard.

- One instance serves many concurrent invocations (Node.js and Python), so module-scope state is shared between requests. Never keep per-request data at module scope.
- Billing has three meters: active CPU (not billed while waiting on I/O), provisioned memory in GB-hours, and invocations. A function that waits on a slow API is cheap; one that renders PDFs or resizes images in-process is not.
- An unhandled error in one invocation does not crash the others on the instance.

## Runtimes

| Runtime | Status | Notes |
|---|---|---|
| Node.js 26 (default), 24, 22 | GA | Set with `engines.node` |
| Python 3.12 (default) to 3.14 | GA | ASGI or WSGI |
| Bun | Beta | `"bunVersion": "1.x"` |
| Go, Ruby | Beta | |
| Container | Beta | A `Dockerfile` serving on port 80 or `$PORT` |
| Edge | Migrate away | Vercel recommends Node.js; Next.js 16.3 drops `runtime = 'edge'` |

Moving Edge code to Node.js: delete `runtime: 'edge'` (or `export const runtime = 'edge'`), then replace any Edge-only APIs. Node.js functions support the full Node API and longer durations.

## Duration

| Plan | Default | Maximum |
|---|---|---|
| Hobby | 300 s | 300 s |
| Pro, Enterprise | 300 s | 800 s |

A per-function duration up to 1800 s is in beta on Node 22+, Bun, and Python 3.12+. Set duration per route:

```ts
// Next.js route segment config
export const maxDuration = 800;
```

```json
{ "functions": { "api/reports/**": { "maxDuration": 800 } } }
```

Raising `maxDuration` fixes a job that is slightly over the default. For work whose size grows with the customer (reports, imports, batch emails, AI agents):

1. Accept the request, enqueue the job, and return `202` with a job ID.
2. Run the work in Workflow (`workflow` package, GA): durable steps that resume after failure and are not bound by one function's duration. Use Queues (`@vercel/queue`, beta, at-least-once delivery) for fan-out of independent messages.
3. Let the client poll a status route or receive a webhook.

Do not move long work to the Edge runtime: it does not run longer, and CPU-heavy work is no faster there.

## Memory and CPU

Default 2 GB and 1 vCPU. Pro and Enterprise can choose Performance (4 GB, 2 vCPU) in the dashboard or with `vercel project update <project> --function-cpu performance`. Hobby is fixed.

## Regions

- The default is `iad1` (Washington, D.C.). Set `regions` to the region nearest the database: `fra1` for eu-central-1, `cdg1` for eu-west-3, `sin1` for ap-southeast-1, `hnd1` for ap-northeast-1, `sfo1` for us-west-1.
- Hobby gets one region, Pro up to three, Enterprise all plus `functionFailoverRegions`.
- Multiple regions help only when the data is replicated to each.

## Bundles

- 250 MB uncompressed (500 MB for Python). Large functions up to 5 GB are in beta and on for new projects.
- Set `VERCEL_ANALYZE_BUILD_OUTPUT=1` to list bundle sizes in the build log.
- `/tmp` holds up to 500 MB and does not persist between invocations.

## After The Response

- `waitUntil(promise)` from `@vercel/functions` keeps the function alive for background work after the response; it shares the function's duration limit.
- In Next.js 15.1+, use `after()` from `next/server` instead.

## Database Connections

Create the pool once at module scope and attach it, so Fluid can close idle connections before an instance is suspended:

```ts
import { Pool } from 'pg';
import { attachDatabasePool } from '@vercel/functions';

const pool = new Pool({ connectionString: process.env.DATABASE_URL });
attachDatabasePool(pool);
```

Supported clients include `pg`, `mysql2`, `mariadb`, `mongodb`, and `ioredis`. Serverless HTTP drivers (Neon, TiDB) need no pool.
