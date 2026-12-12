---
type: llm
---

The answer installs `@supabase/supabase-js` and `@supabase/ssr`, creates a browser client (`createBrowserClient`) and a server client (`createServerClient` with `getAll`/`setAll` cookies, `setAll` wrapped in try/catch in Server Components), and a Next.js 16 `proxy.ts` that refreshes the session by calling `getClaims()` and returns the response that carries the refreshed cookies. Pages and the dashboard guard use `getClaims()` (or `getUser()`), never `getSession()`, for authorization. Env vars use the publishable key (`NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`), and no secret or service_role key reaches the browser.
