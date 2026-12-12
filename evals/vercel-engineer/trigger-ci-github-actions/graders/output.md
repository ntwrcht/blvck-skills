---
type: llm
---

The answer gives a GitHub Actions workflow that runs tests before deploying, then runs `vercel pull` for the right environment, `vercel build`, and `vercel deploy --prebuilt`: preview for pull requests, production (`--prod`) for main. Its primary authentication is OIDC (`permissions: id-token: write` with `vercel/authenticate-cli-action` and a Vercel OIDC policy), presented as the recommended path over a stored `VERCEL_TOKEN`; a token may appear only as a fallback. It turns off the Git integration's own deployments (for example `git.deploymentEnabled: false`) so commits are not deployed twice.
