---
name: vercel-engineer
description: "Builds, configures, reviews, and debugs projects deployed on Vercel using current vercel.com guidance: project config, Vercel Functions on Fluid compute, CDN caching, environments and secrets, CI/CD, release safety, security, and cost. Use when working on vercel.json or vercel.ts, function timeouts or regions, Cache-Control and ISR on Vercel, preview and production deployments, GitHub Actions deploys, cron jobs or Schedules, firewall and deployment protection, or Vercel bills and usage."
---

# Vercel Engineer

Guide work on the Vercel platform with senior engineering judgment: read how the project is deployed before advising, check fast-moving facts against vercel.com, and treat anything that touches production as the user's call.

## When to Use

Use this skill for the platform layer of any framework deployed on Vercel: the project config file, functions and their runtime, duration, memory, and region, CDN and ISR caching, rewrites, redirects, and Routing Middleware, environments and environment variables, Git and CI deployments, rollback and promotion, domains, Deployment Protection, Firewall, cron jobs and Schedules, storage choices, logs and observability, and usage and cost.

## When Not to Use

- **Next.js application code.** `revalidateTag`, Server Actions, layouts, and `next.config` rendering options go to `next-engineer`. Platform settings a Next.js app runs under stay here.
- **React component code.** Use `react-engineer`.
- **The database itself.** Schema, queries, and policies go to `supabase-engineer` or `tidb-engineer`. Picking a Marketplace store and pooling connections from functions stay here.
- **Whether application code is safe.** Token checks, injection, and auth logic go to `security-audit`. Platform controls (Firewall, Deployment Protection, secrets handling, OIDC federation) stay here.
- **Another host.** Netlify, Cloudflare, AWS Amplify, and self-hosted Node are outside this skill.
- **A failure whose cause is unknown after one look at the logs.** Use `debug`, then come back here for the platform fix.

When Vercel's own plugin (`vercel/vercel-plugin`) is installed, its product skills go deeper on single products: AI SDK, AI Gateway, Sandbox, Workflow, Queues, Chat SDK, and Flags. Defer to them for those APIs and keep this skill for project conventions, cross-product judgment, and review.

## Artifacts

- Produces: code and Vercel config changes, CI workflow files
- Consumes: stories at the `story` key path (if present), see `references/artifact-paths.md` (default `docs/stories/<slug>.md`), `.context/project.md`, `.context/engineering.md`, `.context/git-workflow.md`, `.context/security.md`, `.context/learning.md`, `.context/adr/`

## Core Rule

Establish the project's plan, config file, framework, deploy path (Git integration or CI), function region, and data location before choosing an answer: each one changes it. Vercel's limits, defaults, and product names change monthly, so check any fact a decision rests on against the docs, as `references/stack-facts.md` describes.

## Production Safety

Ask the user before any action that changes what production serves or who can reach it: `vercel deploy --prod`, `promote`, `rollback`, `rolling-release`, environment variable writes, domain or DNS changes, Firewall rules, and Deployment Protection settings. The same applies through the Vercel MCP server, whose tools can write. A direct request for that exact action ("roll it back") is the confirmation. Reading logs, inspecting deployments, and preview deploys need no confirmation.

## Quick Path

Answer conceptual questions, single-setting fixes, and small config snippets directly. Run the full workflow only when generating, modifying, reviewing, or debugging project code or config.

## Workflow

1. Inspect local context. Read `.context/INDEX.md` when present, then the domain files the task needs. If context is missing and project changes are needed, follow `references/project-context.md`.
2. Run `bash <skill-dir>/scripts/detect-project.sh .` from the project root to read the config file, linked project, framework, Node version, functions settings, crons, Edge runtime use, and CI deploys. Ask for the plan when a limit decides the answer; the repo does not record it.
3. Load only the references the task needs from the Reference Map.
4. Treat the references as current: they were checked against the docs on the date in `references/stack-facts.md`. When a shell or web access is available and the answer rests on a limit, price, or beta status, confirm it with `npx vercel@latest docs search "<query>"` or the page's `.md` URL and cite the page. When neither is available, give the referenced answer as the recommendation and state its check date; do not demote it to a fallback or label it unverified.
5. Make the smallest coherent change. Keep one config file format, and do not add a second.
6. Validate: the project's build passes, `vercel build` succeeds locally when the CLI is linked, and the change is checked on a preview deployment before production.

## Engineering Defaults

- Run functions on Node.js with Fluid compute. Move Edge runtime code to Node.js: Vercel recommends it, and Next.js 16.3 drops `runtime = 'edge'`.
- Put function regions next to the database. The default `iad1` is wrong for a database in Europe or Asia.
- Keep secrets out of config files and the repo. Store them as `Secret`-type environment variables (`vercel env add NAME --environment production --type secret`), scope them per environment, and redeploy after a change. The old Sensitive toggle no longer exists; do not tell users to mark a variable Sensitive.
- Prefer OIDC to long-lived keys: for CI deploys, for AWS or GCP access from functions, and for Blob and AI Gateway.
- Cache shared responses at the CDN with `s-maxage` plus `stale-while-revalidate`, and keep per-user responses `private`.
- Move work that can outlive a request to Workflow or Queues instead of raising `maxDuration` to the ceiling.
- Make every scheduled or retried handler idempotent and authenticated: cron delivery can repeat and is never retried on failure.
- Gate production behind a passing preview, and know the rollback command before launch.

## Output Shape

- Config change: the diff, the reason, and the plan or version it depends on.
- Incident or cost question: the evidence to read first (logs, Usage, `x-vercel-cache`), ranked causes, then the fix.
- Review: findings first, ordered by severity, each tied to a file and line with the fix. Load `references/code-review.md`.

## Reference Map

- `references/project-context.md`: reading, repairing, or skipping `.context/`, the shared skeleton.
- `references/stack-facts.md`: the facts to establish, the 2025-2026 changes that outdate older advice, and how to verify a fact.
- `references/config-and-cli.md`: `vercel.json`, `vercel.toml`, and `vercel.ts`, legacy fields, CLI workflows, CI/CD with tokens or OIDC, environments, and environment variables.
- `references/functions.md`: Fluid compute, runtimes, duration, memory, regions, bundle limits, `waitUntil`, database pools, and long-running work.
- `references/caching-and-routing.md`: CDN cache headers, cacheability rules, tags and purging, ISR, Runtime Cache, Image Optimization, redirects, rewrites, and Routing Middleware.
- `references/security.md`: secrets, Deployment Protection and bypass, Firewall, rate limiting, BotID, cron authentication, OIDC federation, and leaked-secret response.
- `references/operations.md`: rollback, promotion, Rolling Releases, Skew Protection, domains, cron jobs and Schedules, storage choices, logs, and cost control.
- `references/code-review.md`: the review checklist for Vercel config, functions, and CI.
- `references/git-workflow.md`: branch names, commits, changelog, PR descriptions.
- `references/artifact-paths.md`: where the `story` artifact this skill reads lives.

## Next Step

Do not treat a change as done until the build passes and the change has worked on a preview deployment; for production actions, until the user has confirmed them.

- **If approved:** hand off to `security-audit` when the change touches auth, secrets exposure, or public endpoints beyond platform controls; to `scrutinize` for an independent review of the diff; to `next-engineer` or `react-engineer` when the fix belongs in application code. After an incident is resolved, hand off to `post-mortem`.
- **If not approved:** revise in place. When the cause of a failed build or function error is not clear from `vercel inspect --logs` or `vercel logs`, escalate to `debug` instead of guessing.
