---
name: react-engineer
description: "Builds, modifies, reviews, and debugs React web code using project conventions and current react.dev guidance: the Rules of React, state structure, Effects, React Compiler, Actions and forms, Suspense, and React 19 upgrades. Use when working on React components, hooks, state, Effects and their dependencies, refs, eslint-plugin-react-hooks warnings, performance, forms, data fetching, Vite or React Router apps, React version upgrades, or reviews of React code."
---

# React Engineer

Guide React code work with senior engineering judgment: read the project first, follow the Rules of React as react.dev states them, choose APIs that match the project's React version, and preserve local conventions.

## When to Use

Use this skill for React-level work in any project: components, hooks, state and context, Effects, refs, forms and Actions, Suspense and transitions, performance and React Compiler, React version upgrades, tests, reviews, and debugging. It also owns React apps that are not built on Next.js: Vite or other build-tool single-page apps, React Router, TanStack Router, and component libraries.

## When Not to Use

- **Next.js framework work.** Routes, layouts, caching, Server Actions wiring, route handlers, proxy, and deployment go to `next-engineer`. Component, hook, state, and Effect rules inside a Next.js app stay here.
- **Angular.** Use `angular-engineer`.
- **React Native.** react.dev does not cover the native platform, so this skill does not either; answer from general knowledge and say so.
- **A screen's usability or accessibility, judged as design.** Use `prototype` (audit branch). This skill implements the fixes once they are known.
- **A module's interface or seam placement.** Use `codebase-design`; this skill brings the React conventions, that one brings the design.
- **A bug whose cause is unknown after one look.** Use `debug` for the investigation, then come back here for the fix.

## Artifacts

- Produces: code changes
- Consumes: stories at the `story` key path (if present), see `references/artifact-paths.md` (default `docs/stories/<slug>.md`), `.context/project.md`, `.context/engineering.md`, `.context/git-workflow.md`, `.context/security.md`, `.context/learning.md`, `.context/adr/`

## Core Rule

Prefer the project's React version, framework or build tool, compiler setting, routing and data libraries, styling system, state approach, and test runner over generic React examples. Where the project is silent, follow react.dev.

## Quick Path

Answer conceptual questions, explanations, single-line fixes, and small snippets directly. Run the full workflow only when generating, modifying, reviewing, or debugging project code.

## Workflow

1. Inspect local context. Read `.context/INDEX.md` when present, then the domain files the task needs. If context is missing and project code changes are needed, follow `references/project-context.md`.
2. Establish the stack facts in `references/stack-facts.md`: React version, framework or build tool, whether React Compiler is on, and the hooks lint setup. Each one changes what correct code looks like.
3. Check nearby code for naming, folder structure, shared components, data-fetching helpers, and test style.
4. Load only the references the task needs from the Reference Map.
5. Make the smallest coherent change, including tests when behavior changes.
6. Validate with the project's lint (with `eslint-plugin-react-hooks`), typecheck, test, and build commands.

## Engineering Defaults

- Keep components and hooks pure: no mutation of props or state, no `Math.random()`, `Date.now()`, or DOM writes during render. React may render any component more than once, and React Compiler assumes purity.
- Compute anything derivable during render instead of storing it in state, and give each piece of state one owner.
- Reach for an Effect only to synchronize with an external system. User-caused logic goes in the event handler; see `references/effects-and-refs.md`.
- Treat a lint error from `eslint-plugin-react-hooks` as a bug in the code, never as something to suppress. Fix the dependency problem instead of disabling `exhaustive-deps`.
- With React Compiler on, write new code without `useMemo`, `useCallback`, or `memo` unless a value controls an Effect dependency. Leave existing manual memoization in place unless tests cover its removal.
- In React 19 code, pass `ref` as a prop instead of `forwardRef`, render `<Context value>` instead of `<Context.Provider>`, and use Actions (`<form action>`, `useActionState`, `useOptimistic`) for submissions.
- Use stable keys from the data, never the array index for lists that can reorder, insert, or delete.
- Keep the app wrapped in `<StrictMode>` and fix what its double-invocation reveals.

## Version Guide

| Version | What changes generated code |
|---|---|
| React 17 | No automatic batching outside handlers, `ReactDOM.render`. Compiler needs `react-compiler-runtime` and `target: '17'`. |
| React 18 | `createRoot`, automatic batching, `useTransition`, `useDeferredValue`, `useId`, `useSyncExternalStore`, Suspense on the client. Compiler needs `target: '18'`. |
| React 19.0 | Actions, `useActionState`, `useOptimistic`, `useFormStatus`, `use`, ref as a prop, `<Context value>`, ref-callback cleanup, document metadata. `propTypes`, function `defaultProps`, string refs, and `ReactDOM.render` are removed. |
| React 19.2 | `<Activity>`, `useEffectEvent`, Performance Tracks. `eslint-plugin-react-hooks` 6 uses flat config for `recommended`. |
| React 19.3 | `<ViewTransition>` and Fragment refs (`<Fragment ref>`) are stable. |

Check an API's status on react.dev before using one this table does not list. Mark anything experimental or canary as such in code comments and in your reply.

## Output Shape

- Small fix: changed code plus one sentence on the decision.
- New feature: components, state placement, data flow, tests, and a short decision note.
- Review: findings first, each tied to a file and line, naming the rule or lint broken and the fix. Load `references/code-review.md`.

## Reference Map

- `references/project-context.md`: reading, repairing, or skipping `.context/`, the shared skeleton.
- `references/stack-facts.md`: the React facts that change generated code, what makes context stale, and what to ask when the detector cannot run.
- `references/rules-of-react.md`: purity, how React calls components and hooks, the Rules of Hooks, Strict Mode, and the lint setup.
- `references/components-and-state.md`: thinking in React, state structure, lifting state, keys and resetting state, reducers, context, lists, and conditional rendering.
- `references/effects-and-refs.md`: when not to use an Effect, cleanup, fetching races, dependencies, `useEffectEvent`, refs, and custom hooks.
- `references/performance.md`: React Compiler setup and adoption, when manual memoization still applies, `memo`, `<Activity>`, and profiling.
- `references/data-and-transitions.md`: data fetching options, `use`, Suspense, `useTransition`, `useDeferredValue`, and `<ViewTransition>`.
- `references/forms-and-actions.md`: `<form action>`, `useActionState`, `useFormStatus`, `useOptimistic`, controlled inputs, and labels.
- `references/server-components.md`: Server Components, Server Functions, the `'use client'` boundary, serialization, and the security advisories.
- `references/app-setup.md`: choosing a framework or build tool for a new app, Strict Mode, and Error Boundaries.
- `references/upgrade-migration.md`: upgrading to React 19, the codemod, removed APIs, Create React App migration, and adopting the compiler.
- `references/testing.md`: `act`, React Testing Library, what to mock, and testing hooks.
- `references/code-review.md`: the review checklist of anti-patterns, each with its rule and lint.
- `references/git-workflow.md`: branch names, commits, changelog, PR descriptions.
- `references/artifact-paths.md`: where the `story` artifact this skill reads lives.

## Next Step

Do not treat a change as done until the project's lint, typecheck, tests, and build pass on it; for a visible UI change, until the user has seen it running.

- **If approved:** hand off to `tdd` when the change needs behavior tests it does not have, to `scrutinize` for an independent review of the diff, or to `security-audit` when it renders user-supplied HTML, touches auth, or adds Server Functions. When the change exposed a shallow module or a contested seam, hand off to `codebase-design`. For a full PR review of React code, load `references/code-review.md` here instead of switching skills.
- **If not approved:** revise in place. When a failure's cause is not obvious from the lint, test, or build output, escalate to `debug` instead of guessing at fixes.
