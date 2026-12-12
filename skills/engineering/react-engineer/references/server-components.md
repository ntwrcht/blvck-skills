# Server Components and Server Functions

Server Components need a framework or a compatible bundler. In a Next.js app, the wiring (routing, caching, where actions live) belongs to `next-engineer`; this file covers the React rules that hold in any RSC framework. Server Components and Server Functions are stable for app authors, but the bundler-level APIs do not follow semver within React 19.x.

## Rules

1. There is no directive for Server Components; they are the default in an RSC framework. `'use server'` marks Server Functions, never components.
2. Put `'use client'` as the first statement of a module only where you need state, hooks, event handlers, or browser APIs. It marks that module and everything it imports as client code. The boundary follows the module graph, not the render tree.
3. Props crossing from server to client must be serializable: primitives, arrays, plain objects, `Map`, `Set`, `Date`, typed arrays, JSX, Promises, and Server Functions. Plain functions, class instances, and null-prototype objects cannot cross.
4. Wrap a third-party component that uses hooks, context, or `memo` but lacks `'use client'` in your own client module.
5. Async components are server-only. To defer non-critical data, start the promise on the server without awaiting it, pass it down, and `use()` it in a client component under `<Suspense>`.
6. Treat every Server Function argument as untrusted input: validate it and check authorization inside the function. Use Server Functions for mutations, not reads, and call them in a transition (a form `action` does this for you).
7. "Server Function" is the general term; it is a "Server Action" when passed to `action` or called from one.

Sources: https://react.dev/reference/rsc/server-components, https://react.dev/reference/rsc/use-client, https://react.dev/reference/rsc/use-server, https://react.dev/reference/rsc/server-functions

## Security advisories

In December 2025 react.dev published a critical remote code execution vulnerability in React Server Components (fixed in 19.0.1, 19.1.2, and 19.2.1), followed by denial-of-service and source-exposure issues. Any project using Server Components must run a patched release of its React line and its framework. Check https://react.dev/blog for later advisories before shipping RSC changes, and hand the change to `security-audit` when it adds or changes Server Functions.
