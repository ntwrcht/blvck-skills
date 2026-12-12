# App Setup

## Starting a new app

react.dev recommends starting with a framework. Its rule of thumb: if the app needs routing, it would probably benefit from a framework.

Present that default first, then say whether this app's constraints justify a build tool instead. A routing-led client-only app can still use React Router v7 in framework mode with server rendering turned off (its SPA mode), which keeps loaders and code splitting without a server.

| Choice | When |
|---|---|
| Next.js (App Router) | Full-stack apps, server rendering, Server Components. Hand the framework work to `next-engineer`. |
| React Router v7 (framework mode) | Routing-led apps that want loaders, actions, and optional server rendering |
| Expo | Native apps (outside this skill) |
| TanStack Start (Beta), RedwoodSDK | Listed on react.dev as further options |
| Build tool: Vite, Parcel, or Rsbuild | Client-only apps when the team accepts owning routing, data fetching, code splitting, and rendering strategy, or has a constraint a framework does not fit |

With a build tool, choose the routing library (React Router or TanStack Router) and the data library (TanStack Query, SWR, RTK Query, Apollo, or Relay) up front, and load data in route loaders to avoid fetch waterfalls.

Do not start a new app with Create React App: it was deprecated in February 2025. Migrate existing CRA apps to a framework or a build tool; see `upgrade-migration.md`.

Sources: https://react.dev/learn/creating-a-react-app, https://react.dev/learn/build-a-react-app-from-scratch, https://react.dev/blog/2025/02/14/sunsetting-create-react-app

## Baseline for any new app

- `<StrictMode>` around the root.
- `eslint-plugin-react-hooks` with the `recommended` preset (see `rules-of-react.md`).
- React Compiler enabled from the start, since new code then needs no manual memoization (see `performance.md`).
- TypeScript in strict mode when the team uses TypeScript.
- At least one Error Boundary at the root and around independent regions.

## Error Boundaries

1. Wrap risky or independent subtrees in Error Boundaries. There is no function-component form: use a class with `static getDerivedStateFromError` and `componentDidCatch`, or the `react-error-boundary` package.
2. Boundaries do not catch errors from event handlers, async code outside a transition, server rendering, or the boundary itself. Errors thrown inside `startTransition` and form actions are caught.
3. Log through the root options `onCaughtError`, `onUncaughtError`, and `onRecoverableError` on `createRoot`.
4. Never wrap child rendering in `try`/`catch`; the `error-boundaries` lint flags it.

Sources: https://react.dev/reference/react/Component, https://react.dev/reference/react-dom/client/createRoot
