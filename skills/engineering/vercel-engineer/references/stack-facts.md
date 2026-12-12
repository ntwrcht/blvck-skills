# Vercel Stack Facts

The Vercel facts a task must establish before changing code or config. The shared skeleton for reading, repairing, or skipping `.context/` is `references/project-context.md`; this file is what it points at.

## Recorded In Context

`.context/project.md` holds the deployment section when the project records it: Vercel plan, config file, framework preset, production branch, deploy path, function region, and where the data lives. Ask before answering when the plan is blank and a limit decides the answer.

## Facts That Change The Answer

| Fact | Where to find it | Why it matters |
|---|---|---|
| Plan (Hobby, Pro, Enterprise) | Ask; `vercel teams ls` shows teams, not plans | Duration ceiling, regions, cron frequency, custom environments, Rolling Releases, Firewall rule counts |
| Config file | `vercel.json`, `vercel.toml`, or `vercel.ts` at the project root | A project uses one; edit that one |
| Framework preset | `framework` in config, else `package.json` | ISR, image optimization, and middleware support differ per framework |
| Deploy path | `.github/workflows/*` calling `vercel`, `git.deploymentEnabled` in config | Git integration and CI deploys must not both run |
| Function region and data location | `regions` in config; the database host | Cross-region queries add latency to every request |
| Fluid compute | `fluid` in config; on for projects created since 2025-04-23 | Pricing by active CPU, instance concurrency, pool handling |
| Node.js version | `engines.node` in `package.json`; default 26.x | Runtime APIs and the 1800 s duration beta |
| Monorepo | `turbo.json`, workspaces, Root Directory per project | One Vercel project per app; skipping unaffected builds |

## Checked 2026-12-12: Changes That Outdate Older Advice

| Change | Since |
|---|---|
| Fluid compute is the default for new projects | 2025-04-23 |
| Vercel Postgres and KV moved to Marketplace (Neon, Upstash) | 2024-12 |
| `vercel.ts` (`@vercel/config`) and `vercel.toml` join `vercel.json`; `now.json` is removed | 2025-12 to 2026-03 |
| Edge runtime: migrate to Node.js; Next.js 16.3 drops `runtime = 'edge'` | 2026 |
| Routing Middleware runs on Node.js by default, configured with the `proxy` key | 2026 |
| Edge Config is renamed Global Config (`@vercel/global-config`) | 2026-07-29 |
| Environment variables are typed Config or Secret, replacing the Sensitive toggle | 2026-08-24 |
| Data Cache merges into Runtime Cache for new teams | 2026-10-30 |
| Node.js 26 is the default runtime | 2026-10-29 |
| Schedules (public beta) replace Cron Jobs, now labelled legacy | 2026-11-05 |
| Spend Management budgets per project and product | 2026-11-16 |
| CLI accepts CI OIDC tokens; Vercel recommends moving CI off personal tokens | 2026-12-04 |

## Verify Before Relying On A Fact

Limits, prices, and beta status in these references were checked on the date above; use them as current. When tools allow, confirm a value a decision rests on:

- `npx vercel@latest docs search "<query>"` searches the docs without logging in.
- Append `.md` to any `vercel.com/docs` URL to read the page as Markdown.
- `vercel.com/changelog` lists every platform change by date.

Cite the page in the answer. When the docs and this file disagree, the docs win; tell the user the reference is out of date. When the docs cannot be reached, recommend what this file says and give its check date.

## Stale When

Offer to update the relevant `.context/` domain file when the user mentions, or the repo shows:

- A plan change
- A config file format change, or a move between Git integration and CI deploys
- A new function region or a database move
- A framework or Node.js major upgrade
- A new storage integration, or a migration off Edge Config, KV, or Postgres
- A domain, production branch, or custom environment change

## Ask For

The bundled detector (`scripts/detect-project.sh`) reads the config file, `.vercel/project.json`, `package.json`, CI workflows, and the source tree. If it cannot run, ask for:

- Vercel plan
- Framework, and the config file in use
- How production deploys happen: Git integration or CI
- Function region, and where the database runs
- Production branch, and whether custom environments exist

## Read Anyway

Still read the config file and `package.json`. Those two reads cost nothing and prevent advice written for a different framework or a legacy config shape.
