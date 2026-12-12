# Platform Security

Checked 2026-12-12 against vercel.com/docs. Application-level security (auth logic, injection, token validation) goes to `security-audit`.

## Secrets

- Store secrets as Secret environment variables, scoped to the environments that need them. Turn on the team policy "Separate Production Secret Values" so previews never hold production keys.
- Never put a secret in `vercel.json` (`env`), a `NEXT_PUBLIC_` or `VITE_` variable, or client code: those ship to the browser or the repo.
- A secret committed to git is compromised. Rotate it at the provider first, then store the new value as a Secret variable and redeploy. Removing it from the file does not help; it is in history.
- A secret baked into a static bundle stays in the CDN under an immutable URL. After rotating, remove it with `POST https://api.vercel.com/v1/edge-cache/dangerously-delete-immutable-static`.
- Build logs redact Secret values of 32 characters or more; shorter ones may print.

## OIDC Federation

Functions and builds get a short-lived `VERCEL_OIDC_TOKEN`. Use it in place of long-lived cloud keys:

- AWS: `awsCredentialsProvider({ roleArn: process.env.AWS_ROLE_ARN })` from `@vercel/oidc-aws-credentials-provider`, with an IAM role trusting `https://oidc.vercel.com/<team-slug>`.
- GCP: Workload Identity Federation with `getVercelOidcToken()` from `@vercel/oidc`.
- Vercel Blob and AI Gateway use OIDC by default.
- Locally, `vercel env pull` writes a token that lasts 12 hours. Never cache the token in code.

## Deployment Protection

- Standard Protection (all plans, the default for new projects) puts Vercel Authentication on every deployment except production domains. Keep it on: unprotected previews leak unreleased work and get indexed.
- Password Protection is a paid Pro add-on; Trusted IPs is Enterprise.
- Automation (E2E tests, webhooks) reaches protected previews with Protection Bypass for Automation: send `x-vercel-protection-bypass: $VERCEL_AUTOMATION_BYPASS_SECRET`, plus `x-vercel-set-bypass-cookie: true` for browser tests. Trusted Sources allow OIDC-authenticated callers instead of a shared secret.

## Firewall

Order: DDoS mitigation, IP blocks, team rules, project custom rules, managed rulesets. Changes apply in seconds without a deploy.

- DDoS mitigation is automatic on all plans, and blocked traffic is not billed.
- Custom rules: log, deny, challenge, bypass, rate limit, or redirect, matching path, headers, IP, country, `bot_category`, and Tor, VPN, or proxy traffic. Start a new rule in log mode, read the matches, then switch it to deny.
- Managed rulesets: Bot Protection and AI Bots on all plans; OWASP Core Rule Set on Enterprise.
- Attack Challenge Mode (free, 1, 6, or 24 hours) challenges all visitors during an attack; verified bots, your own functions, and cron jobs pass.
- Make sure deny and challenge rules exclude cron and webhook paths.

## Rate Limiting and Bots

- Rate limit rules are fixed-window on all plans; counters are per region. Create the rule in the dashboard, then call it from code where the key is app-specific:

```ts
import { checkRateLimit } from '@vercel/firewall';

const { rateLimited } = await checkRateLimit('login-attempts', { request, rateLimitKey: email });
if (rateLimited) return new Response('Too many attempts', { status: 429 });
```

- BotID stops automated abuse of sensitive endpoints (signup, checkout, AI calls): `initBotId({ protect: [{ path: '/api/checkout', method: 'POST' }] })` in `instrumentation-client.ts`, then `const { isBot } = await checkBotId()` from `botid/server` in the handler.

## Scheduled and Webhook Endpoints

Cron and Schedule paths are public URLs. Check the secret on every request:

```ts
export async function GET(request: Request) {
  if (request.headers.get('authorization') !== `Bearer ${process.env.CRON_SECRET}`) {
    return new Response('Unauthorized', { status: 401 });
  }
  // idempotent work here
}
```

`CRON_SECRET` must be at least 16 characters; a new value applies after a redeploy. Verify webhook signatures with the sender's SDK, not a shared query parameter.
