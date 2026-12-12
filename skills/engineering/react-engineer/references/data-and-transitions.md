# Data Fetching, Suspense, and Transitions

## Where data loading goes

In order of preference:

1. The framework's or router's data loading (React Router loaders, TanStack Router loaders, Server Components). Prefetch in loaders to avoid waterfalls.
2. A client cache: TanStack Query, SWR, RTK Query, Apollo, or Relay.
3. A fetch in an Effect with race handling, as `effects-and-refs.md` shows. Suspense cannot see it.

Sources: https://react.dev/learn/build-a-react-app-from-scratch, https://react.dev/learn/you-might-not-need-an-effect

## `use` with Suspense

Create the promise before render (in a loader, an event handler, a Server Component, or a cache) and read it with `use(promise)` inside a `<Suspense>` boundary. Never create it during render: `use(fetch('/api'))` makes a new promise every render and never settles. A rejected promise goes to the nearest Error Boundary. Source: https://react.dev/reference/react/use

## Suspense boundaries

- Place boundaries where you want the loading sequence to reveal content, not around every component.
- Wrap navigations in `startTransition` so already-visible content is not replaced by a fallback.
- Change the boundary's `key` when navigating to different content (another profile) so the fallback shows for the new content.
- `<Suspense defer>` is experimental; do not use it in production code.

Source: https://react.dev/reference/react/Suspense

## `useTransition` and `startTransition`

1. Mark non-urgent updates as transitions so urgent input stays responsive.
2. In `startTransition(async () => { ... })`, wrap each state update that runs after an `await` in its own `startTransition`.
3. Do not use a transition for a controlled text input's value; keep the input state urgent and defer the expensive part with `useDeferredValue`.
4. Transitions that run in parallel can finish out of order. Use `useActionState` or a form action when order matters.
5. Name callback props that run in a transition `action` or `somethingAction`, and `await` them.

Source: https://react.dev/reference/react/useTransition

## `useDeferredValue`

Use it instead of debouncing or throttling slow rendering. Pass primitives or objects created outside render, and pair it with a `memo` child (or React Compiler) so the slow part skips stale renders. Debounce remains the right tool for cutting network requests. Source: https://react.dev/reference/react/useDeferredValue

## `<ViewTransition>` (React 19.3)

Animates updates that happen inside a transition, a Suspense reveal, or a deferred value. Plain state updates do not animate. Around Suspense, `<ViewTransition update="auto" default="none">` animates only the fallback-to-content change. DOM only. Source: https://react.dev/blog/2026/09/09/react-19-3

`addTransitionType` and `browser()` from `react-dom` have no stated stability status on react.dev; check before relying on them.
