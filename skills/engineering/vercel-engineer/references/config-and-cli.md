# Config, CLI, and Environments

Checked 2026-12-12 against vercel.com/docs. Verify limits before relying on them (see `references/stack-facts.md`).

## Config File

A project uses exactly one of `vercel.json`, `vercel.toml`, or `vercel.ts`. Keep the one the project has. For a new project, use `vercel.json`; choose `vercel.ts` when config must be typed or computed at build time.

```json
{
  "$schema": "https://openapi.vercel.sh/vercel.json",
  "regions": ["fra1"],
  "functions": { "api/reports/**": { "maxDuration": 800 } },
  "headers": [{ "source": "/assets/(.*)", "headers": [{ "key": "Cache-Control", "value": "public, max-age=31536000, immutable" }] }]
}
```

```ts
// vercel.ts: runs at build time and must export `config`; property names match vercel.json
import { routes, type VercelConfig } from '@vercel/config/v1';

export const config: VercelConfig = {
  rewrites: [routes.rewrite('/api/(.*)', 'https://backend.example.com/$1')],
  redirects: [routes.redirect('/old-docs', '/docs', { permanent: true })],
};
```

Avoid the lower-level `routes` array in new config: it cannot be combined with `rewrites`, `redirects`, or `headers`. Current fields: `framework`, `buildCommand`, `installCommand`, `outputDirectory`, `ignoreCommand` (exit 0 skips the build, exit 1 builds), `rewrites`, `redirects`, `headers`, `bulkRedirectsPath`, `cleanUrls`, `trailingSlash`, `regions`, `functions`, `fluid`, `bunVersion`, `proxy`, `schedules`, `git`.

`functions` takes a glob with `runtime`, `maxDuration` (seconds or `"max"`), `includeFiles`, `excludeFiles`, `supportsCancellation`, and per-function `regions`. Under Fluid compute, memory is set in the dashboard or with `vercel project update <project> --function-cpu performance`, not in the config file.

### Legacy fields to remove

| Field | Replace with |
|---|---|
| `version`, `name`, `scope` | Nothing; delete |
| `builds` | Framework detection plus `functions`; never combine the two |
| `env`, `build.env` | Environment variables in the dashboard or `vercel env add` |
| `crons` | `schedules` (see `references/operations.md`) |
| `now.json` | Support removed 2026-03-31 |

## Local CLI

| Task | Command |
|---|---|
| Link a directory to a project | `vercel link` (writes `.vercel/project.json`; `--repo` for a monorepo) |
| Pull settings and env for `vercel build` / `vercel dev` | `vercel pull --yes --environment=preview` |
| Write env vars to a file | `vercel env pull .env.local` (merges, keeps local-only keys) |
| Run a command with env, no file | `vercel env run -e preview -- npm test` |
| Add a variable | `vercel env add NAME --environment production --type secret` (CLI 64.6+) |
| Build locally like Vercel | `vercel build` (writes `.vercel/output`) |
| Preview deploy | `vercel deploy` |
| Inspect a deployment | `vercel inspect <url> --logs` |
| Runtime logs | `vercel logs --environment production --query 'level:error' --since 1h` |
| 5xx at the CDN | `vercel logs requests --query 'httpStatus >= 500'` |

`vercel logs` was rewritten in CLI 64: it shows the last 30 minutes by default and `--follow` is deprecated. Install `vercel@latest` before trusting older flags.

## CI/CD

Choose one deploy path. If CI deploys, turn off Git integration deploys so each commit deploys once:

```json
{ "git": { "deploymentEnabled": false } }
```

GitHub Actions with OIDC (recommended since 2026-12; no stored token):

```yaml
name: deploy
on:
  pull_request:
  push:
    branches: [main]
permissions:
  contents: read
  id-token: write
env:
  VERCEL_ORG_ID: ${{ vars.VERCEL_ORG_ID }}
  VERCEL_PROJECT_ID: ${{ vars.VERCEL_PROJECT_ID }}
jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with: { node-version: 24 }
      - run: npm ci && npm test
      - run: npm i -g vercel@latest
      - uses: vercel/authenticate-cli-action@v1.0.0
        with: { team: ${{ vars.VERCEL_ORG_ID }} }
      - name: Preview
        if: github.event_name == 'pull_request'
        run: |
          vercel pull --yes --environment=preview
          vercel build
          vercel deploy --prebuilt
      - name: Production
        if: github.ref == 'refs/heads/main'
        run: |
          vercel pull --yes --environment=production
          vercel build --prod
          vercel deploy --prebuilt --prod
```

The OIDC path needs a policy created once: `vercel oidc-policies create --issuer https://token.actions.githubusercontent.com --claim aud=https://github.com/<owner> --claim repository=<owner>/<repo> --command deploy --project <project>`. Store the org and project IDs as repository variables; they are not secrets. Check the action's current version on GitHub before pinning.

With a stored token instead, set `VERCEL_TOKEN` as a secret in the job's `env` (not `--token` on the command line, which leaks into logs) and drop the authenticate step.

Notes:

- System environment variables are missing at build time with `--prebuilt`; read them at runtime.
- With `--prebuilt`, Next.js Skew Protection needs a custom deployment ID.
- `vercel deploy --prod --skip-domain` stages a production build without serving it; `vercel promote` serves it later.
- For Rolling Releases in CI, use `vercel rolling-release start|complete`, not `vercel promote`.
- Fork pull requests need authorization before Vercel deploys them.

## Environments

- Every project has Production, Preview, and Development. Custom environments such as `staging` are Pro and Enterprise only.
- The first deployment of a new project is production.
- Preview variables can be scoped to one branch; a branch value overrides the general Preview value.
- A variable change applies only to new deployments. Redeploy after changing one.
- Variables are typed Config or Secret. Secret values are write-only after saving, and Secret is the default for Production, Preview, and custom environments.
- Total environment size is 64 KB per deployment.

### System variables

| Variable | Use |
|---|---|
| `VERCEL_ENV` | `production`, `preview`, or `development` (a custom environment reports `preview`) |
| `VERCEL_TARGET_ENV` | The custom environment's name |
| `VERCEL_URL` | This deployment's host, without `https://`; differs per deployment |
| `VERCEL_BRANCH_URL` | The stable branch URL |
| `VERCEL_PROJECT_PRODUCTION_URL` | The production host, set even in previews; use for canonical links and OG images |
| `VERCEL_GIT_COMMIT_SHA`, `VERCEL_GIT_COMMIT_REF` | Build metadata |

Turning off "Automatically expose System Environment Variables" also turns off Skew Protection.

Keep previews out of search engines: send `noindex` when `VERCEL_ENV === 'preview'`, or keep Deployment Protection on.
