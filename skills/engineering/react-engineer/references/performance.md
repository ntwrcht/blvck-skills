# Performance and React Compiler

## Order of work

1. Measure first: React DevTools Profiler and Performance Tracks, in a production build with CPU throttling.
2. Remove the causes that make memoization necessary: pass JSX as `children`, keep state local, keep render pure, remove Effects that set state, remove needless dependencies.
3. Then use React Compiler, or targeted manual memoization when the compiler is off.

Sources: https://react.dev/reference/react/useMemo, https://react.dev/reference/react/memo

## React Compiler

The compiler (stable since 1.0, October 2025) memoizes components and hooks automatically. It works with React 17 and later.

### Memoization advice with the compiler on

- New code: rely on the compiler. Use `useMemo` or `useCallback` only for precise control, such as a value used as an Effect dependency.
- Existing code: leave manual memoization in place, or remove it only with test coverage, because removing it can change compilation output.
- Flag new `useMemo`, `useCallback`, or `memo` in review unless it controls an Effect dependency.

Source: https://react.dev/learn/react-compiler/introduction

### Setup

| Stack | How |
|---|---|
| Babel-based build | `babel-plugin-react-compiler`, first in the Babel plugin list |
| Vite | `@vitejs/plugin-react` with the compiler Babel plugin or preset, as https://react.dev/learn/react-compiler/installation shows for the installed plugin version |
| Next.js | the `reactCompiler` option in `next.config.*` |
| Expo SDK 54+ | on by default |
| React 17 or 18 | add `react-compiler-runtime` and set the compiler's `target` to `'17'` or `'18'` |

Pin an exact compiler version when test coverage is thin. Confirm it works with the "Memo ✨" badge in React DevTools. Source: https://react.dev/learn/react-compiler/installation

### Incremental adoption

- Limit it to directories with Babel `overrides`, or set `compilationMode: 'annotation'` and opt components in with `"use memo"`.
- `"use no memo"` opts one component out. Treat it as temporary: fix the rule violation, then remove the directive.
- The compiler skips any component where it finds a Rules of React violation, so fixing lint errors also widens what it optimizes.

Source: https://react.dev/learn/react-compiler/incremental-adoption

### Limits

It memoizes components and hooks, not arbitrary functions, and memoization is not shared between components. Its correctness depends on the code following the Rules of React. Source: https://react.dev/learn/react-compiler/introduction

## Manual memoization without the compiler

Add `useMemo` only when one of these holds; `useCallback` follows the same rules for functions:

- The calculation is measurably slow (about 1 ms or more in a production build) and its inputs rarely change.
- The value is passed to a component wrapped in `memo`.
- The value is a dependency of another hook.

With `memo`, pass few, primitive props. One always-new object or function prop defeats it. A custom `arePropsEqual` must compare every prop, functions included; avoid deep equality.

Sources: https://react.dev/reference/react/useMemo, https://react.dev/reference/react/useCallback, https://react.dev/reference/react/memo

## `<Activity>` (React 19.2)

`<Activity mode="hidden">` hides UI while keeping its state and DOM, and can pre-render a likely next screen at low priority. Hidden Effects are cleaned up. Media and iframes keep playing unless you pause them in a layout Effect cleanup, and data fetched in Effects is not pre-rendered. Source: https://react.dev/reference/react/Activity
