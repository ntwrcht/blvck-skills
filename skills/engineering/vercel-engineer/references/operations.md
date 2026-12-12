# Operations

Checked 2026-12-12 against vercel.com/docs. Verify limits before relying on them (see `references/stack-facts.md`). Every command here that changes production needs the user's confirmation first.

## Releases

| Need | Command or feature | Plan |
|---|---|---|
| Undo a bad production deploy | `vercel rollback [url]` (Instant Rollback) | Hobby: previous deploy only; Pro: any |
| Serve a staged or preview build | `vercel promote <url>` | All |
| Shift traffic in stages | Rolling Releases: `vercel rolling-release start` / `complete` | Pro, Enterprise |
| Old clients calling new servers | Skew Protection (on by default for new projects) | Pro, Enterprise |

- After a rollback, new production deploys stop being assigned the production domains until you run `vercel promote`. Say so when you roll back, or the next deploy will look "stuck".
- A rollback restores the old build's environment variables and cron definitions.
- Pair Rolling Releases with Skew Protection, and set the final stage to 100%.
- Before a launch, write down the current production deployment URL and the rollback command.

## Domains

- `vercel domains add example.com <project>`. Apex domains use an A record and subdomains a CNAME; copy the exact targets from the dashboard, since CNAME targets are now per project.
- Make `www` the primary domain and redirect the apex to it.
- Wildcard domains need Vercel nameservers, or `_acme-challenge` delegated to `ns1.vercel-dns.com` and `ns2.vercel-dns.com`.
- Vercel does not serve AAAA (IPv6) records.

## Cron Jobs and Schedules

Cron Jobs (`crons` in config) are legacy. Schedules replace them (public beta since 2026-11-05) and add IANA time zones, one-time runs, preview environments, and queue targets.

```json
{ "schedules": { "charge-renewals": { "schedule": "0 * * * *", "path": "/api/cron/charge-renewals", "requestMethod": "GET" } } }
```

- Keep each `path` and `schedule`, and add `"requestMethod": "GET"`: path schedules send `POST` by default, Cron Jobs send `GET`, and a GET-only handler would return 405.
- Remove the `crons` entry in the same change, or the job runs twice.
- Schedules default to UTC like Cron Jobs. If you add a `timezone`, rewrite the cron expression so the run time stays the same.
- The `CRON_SECRET` header and `vercel-cron/1.0` user agent carry over, so the route's auth check keeps working.
- To remove the public URL entirely, switch later to a function target (`handleSchedule` from `@vercel/schedules`), keeping the same schedule name.
- Schedules can be enabled, disabled, or run manually without a redeploy.
- Because Schedules is in beta, keep Cron Jobs for a critical job until the user accepts beta status.
- Cron Jobs run in UTC, on production only, at most once a day on Hobby (within the hour) and once a minute on Pro.
- Neither retries a failed run, and delivery can repeat. Make the handler idempotent (a unique key per period, or a lock) and alert on failure.
- Redirects are not followed: a `trailingSlash` mismatch silently breaks the job.
- Authenticate with `CRON_SECRET` (see `references/security.md`).

## Storage

| Need | Use |
|---|---|
| Postgres | Marketplace: Neon, Supabase, Prisma Postgres, or AWS Aurora (Vercel Postgres moved to Neon) |
| Redis or key-value | Marketplace: Upstash or Redis (Vercel KV moved to Upstash) |
| Files and uploads | Vercel Blob; choose public or private when creating the store, since it cannot change later |
| Flags, redirect lists, small config read on every request | Global Config (formerly Edge Config): 1 MB per store, writes visible within 10 s |
| Per-region cache for computed values | Runtime Cache (see `references/caching-and-routing.md`) |

Install Marketplace stores with `vercel install <integration>`; they add environment variables to the project. Blob authenticates with OIDC by default; `BLOB_READ_WRITE_TOKEN` is only for client uploads or use outside Vercel. Upgrade to `@vercel/global-config` before connecting a new Global Config store.

## Logs and Observability

- Runtime log retention: Hobby 1 hour, Pro 1 day, Enterprise 3 days, 30 days with Observability Plus. Read logs during the incident, or set up a Drain (Pro and Enterprise) for anything you need later.
- `vercel logs --environment production --query 'level:error' --since 1h`; `vercel inspect <url> --logs` for build output.
- Traces: `registerOTel({ serviceName: 'app' })` from `@vercel/otel` in `instrumentation.ts`.
- Speed Insights measures real-user Core Web Vitals; Web Analytics counts visits without cookies.

## Cost

When a bill jumps, read before guessing:

1. Open Usage, break it down by product and project, and compare with the previous month. Find the one or two meters that moved.
2. Match the meter to its usual cause:

| Meter up | Usual cause | Fix |
|---|---|---|
| Function invocations, active CPU | Bot or crawler traffic, uncached routes, polling clients | Firewall Bot Protection and AI Bots rulesets, `s-maxage` on shared routes, longer polling intervals |
| ISR writes | Revalidating too often, or output that changes every render | Longer `revalidate`, tag-based revalidation, no timestamps in output |
| Image transformations | Open `remotePatterns`, many widths, user-uploaded images | Restrict sources, fewer sizes, pre-size uploads |
| Fast Data Transfer | Large assets, uncompressed responses, hotlinking | Compress, move big files to Blob, block hotlinkers |
| Middleware invocations | Broad `matcher` | Narrow the matcher |

3. Check Observability for the top paths and user agents behind the spike.
4. Prevent a repeat with Spend Management (Pro): budgets per team, project, or product, alerts at 50, 75, and 100%, and an optional pause of production deployments, which takes the site offline at the limit. `vercel billing budgets set --project <project> --amount 100`. Spend is checked every few minutes, so set the budget below the real cap.
