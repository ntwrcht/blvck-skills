# Code Review Checklist

Review Vercel config, functions, and CI in this order. Report findings first, by severity, each tied to a file and line with the fix.

## Blocking

| Finding | Why | Fix |
|---|---|---|
| Secret in config, repo, or a public env prefix | Leaked to the repo or the browser | Rotate at the provider, store as a `Secret`-type variable (`--type secret`), redeploy |
| Cron, Schedule, or webhook route without auth | Anyone can trigger it | Check `CRON_SECRET` or the webhook signature |
| Scheduled or retried job not idempotent | Delivery can repeat; charges or emails double | Idempotency key per period, or a lock |
| Per-user response cached at the CDN | One user's data served to others | `private`, or no `s-maxage` on that route |
| Git integration and CI both deploying | Every commit deploys twice | `git.deploymentEnabled: false`, or drop the CI deploy |
| Preview deployments unprotected and holding production secrets | Leaks data and unreleased work | Standard Protection; separate production secret values |

## Major

| Finding | Why | Fix |
|---|---|---|
| `runtime: 'edge'` | Vercel recommends Node.js; Next.js 16.3 drops it | Remove; move to Node.js |
| Function region far from the database | Latency on every query | Set `regions` near the data |
| Legacy `builds`, `env`, `version`, `name`, `scope`, or `now.json` | Deprecated; `builds` blocks `functions` | Remove; use framework detection and `functions` |
| `crons` in config | Cron Jobs are legacy; Schedules replace them (public beta) | Name Schedules as the replacement in the review. Migrate now, or after launch for a critical job, removing `crons` in the same change |
| Long job raised to `maxDuration` ceiling | Fails again as data grows | Workflow or Queues, return 202 |
| Shared route with `set-cookie` or only `max-age` | Never cached at the CDN | Split session work out; add `s-maxage` |
| Pool created per request | Connection exhaustion under Fluid | Module-scope pool plus `attachDatabasePool` |
| Open image `remotePatterns` | Anyone can spend transformations | List exact hosts and paths |
| CI uses `--token` on the command line | Token appears in logs | `VERCEL_TOKEN` env, or OIDC |

## Minor

| Finding | Fix |
|---|---|
| Non-deterministic output in ISR pages | Remove timestamps and random values |
| Broad middleware `matcher` | Match only the paths that need logic |
| No `noindex` on previews | Send it when `VERCEL_ENV === 'preview'` |
| Missing `$schema` in `vercel.json` | Add `https://openapi.vercel.sh/vercel.json` |
| `trailingSlash` mismatch with cron paths | Match the path exactly; cron does not follow redirects |
