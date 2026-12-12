# Caching and Routing

Checked 2026-12-12 against vercel.com/docs. Verify limits before relying on them (see `references/stack-facts.md`).

## Is The Response Cacheable

The Vercel CDN caches a function response only when all of these hold:

- Method is `GET` or `HEAD`, and the request has no `Authorization` header.
- Status is 200, 404, 410, 301, 302, 307, or 308, and the body is at most 10 MB.
- The response has no `set-cookie`, no `private`, `no-cache`, or `no-store`, and no `Vary: *` or `Vary: Cookie`.
- A CDN directive is present: `s-maxage`, or a `CDN-Cache-Control` / `Vercel-CDN-Cache-Control` header.

`max-age` alone targets browsers; the CDN ignores it. The default function header is `public, max-age=0, must-revalidate`, which caches nothing.

## Headers

Precedence: `Vercel-CDN-Cache-Control` > `CDN-Cache-Control` > `Cache-Control`. `Vercel-CDN-Cache-Control` is consumed by Vercel and never forwarded. When only `Cache-Control` is set, Vercel strips `s-maxage` and `stale-while-revalidate` before the browser sees it.

| Content | Header |
|---|---|
| Same for every user | `Cache-Control: max-age=0, s-maxage=86400, stale-while-revalidate=60` |
| Changes every few minutes | `Cache-Control: max-age=0, s-maxage=60, stale-while-revalidate=300` |
| Per user | `Cache-Control: private, max-age=0` |
| Hashed static assets | `Cache-Control: public, max-age=31536000, immutable` |

Headers set by the function override `headers` in the config file. Split a route that mixes public data and session work: the public read must not touch the session or set a cookie.

## Verify

Request the URL twice and read `x-vercel-cache`: `MISS` then `HIT` (or `STALE` while revalidating). `PRERENDER` means a static or ISR page. The cache is regional and best-effort: rarely requested paths are evicted, so a `MISS` in a quiet region is normal.

## Invalidation

- Tag responses with the `Vercel-Cache-Tag: products,product-123` header, `addCacheTag()` from `@vercel/functions`, or Next.js `cacheTag()`. Limits: 256 bytes per tag, 128 tags per response.
- `invalidateByTag()` marks entries stale and refreshes in the background. `dangerouslyDeleteByTag()` deletes them, and the next requests all hit the origin at once; use it only when stale content must never be served.
- CLI: `vercel cache invalidate --tag products`, `vercel cache dangerously-delete --tag products`, `vercel cache invalidate --srcimg /hero.png`.
- A tag purge clears the CDN, Runtime Cache, and Data Cache together.
- The cache key (method, URL, host, deployment, scheme) is not configurable. Query strings are part of it for functions, so normalize or drop tracking parameters before they fragment the cache.

## ISR

Supported for Next.js, SvelteKit, Nuxt, Astro, and Gatsby. ISR adds request collapsing, global purge in about 300 ms, and durable storage that header-only caching lacks.

- Reads and writes are billed in 8 KB units. A revalidation whose output is unchanged costs no write, so keep `new Date()`, random IDs, and per-request values out of the rendered output.
- A failed revalidation keeps serving the stale page and retries after 30 s.
- Tag-based revalidation covers every domain in the project and environment; path revalidation covers one.

## Runtime Cache

A regional key-value cache for functions (`getCache()` from `@vercel/functions`: `get`, `set` with `ttl` and `tags`, `expireTag`). Items up to 2 MB. It is ephemeral and separate per environment; never use it as a store of record. The Next.js Data Cache is merging into it.

## Image Optimization

- Billed per transformation, plus cache reads and writes. Hobby includes 5,000 transformations a month; beyond that, new images return 402.
- Restrict sources with `remotePatterns` and `localPatterns`. An open pattern lets anyone spend your transformations.
- Limit generated widths (`deviceSizes`, `imageSizes` in Next.js) to the sizes the layout uses.
- Transformed images are cached up to 31 days and kept across deployments.

## Redirects, Rewrites, and Middleware

| Need | Use |
|---|---|
| Fixed URL moves, up to 2,048 | `redirects` in config; prefer 307 and 308 |
| Thousands of redirects | Bulk redirects (`bulkRedirectsPath`, Pro and Enterprise) |
| Change a rule without deploying | Project Routing Rules in the dashboard |
| Emergency block or redirect | Firewall rule (applies in seconds, runs first) |
| Proxy to another origin | External `rewrites`; send a secret header and check it at the origin |
| Logic per request (auth gate, geo, A/B) | Routing Middleware |

Routing Middleware (`proxy.ts`, or `middleware.ts`, configured with the `proxy` key) runs on Node.js by default and is billed as Fluid compute on every matched request. Keep its `matcher` narrow, and use a static rule when no code is needed. Its runtime must match the app's, or the build fails with `proxy_runtime_mismatch`.

External rewrites honor the origin's cache headers by default for projects created since 2026-04-06; older projects opt in with the `x-vercel-enable-rewrite-caching` header.
