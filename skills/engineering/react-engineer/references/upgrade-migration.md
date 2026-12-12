# Upgrades and Migrations

## React 18 to 19

1. Upgrade to React 18.3 first. It is 18.2 plus warnings for every API React 19 removes or changes. Fix those warnings.
2. Upgrade `react`, `react-dom`, and `@types/react` / `@types/react-dom` together. The new JSX transform is required.
3. Run the official codemods: `npx codemod@latest react/19/migration-recipe`. TypeScript changes have their own recipe in the upgrade guide.
4. Fix what the codemods leave, using the table below.
5. Plan the follow-up cleanups that are optional in 19: drop `forwardRef` because `ref` is now a regular prop on function components, and replace `<Context.Provider>` with `<Context value>`. Both still work, so they need not block the upgrade.
6. Verify: typecheck, the test suite, the app under `<StrictMode>` in development, then a staged rollout watching error rates.

Source: https://react.dev/blog/2024/04/25/react-19-upgrade-guide

| Removed or changed | Replacement |
|---|---|
| `ReactDOM.render`, `ReactDOM.hydrate` | `createRoot(el).render(<App />)`, `hydrateRoot` |
| `unmountComponentAtNode` | `root.unmount()` |
| `findDOMNode` | DOM refs |
| `propTypes` on any component (checks are removed) | TypeScript, or validation at the data boundary |
| `defaultProps` on function components | Default parameters: `function Button({ size = 'md' })`. Classes keep `defaultProps`. |
| Legacy context (`contextTypes`, `getChildContext`) | `createContext` with `static contextType` or `useContext` |
| String refs (`ref="input"`) | Ref callbacks or `createRef` |
| Module pattern factories, `createFactory` | Plain function components, JSX |
| `react-dom/test-utils` | `act` from `react`; the other helpers are removed |
| `react-test-renderer/shallow` | `react-shallow-renderer`, or better, React Testing Library |
| `useFormState` | `useActionState` from `react` |
| `element.ref` | `element.props.ref` |
| UMD builds | An ESM CDN |

Not removed yet, but unnecessary in new code: `forwardRef` (`ref` is now a regular prop) and `<Context.Provider>` (render `<Context value>`). Both are planned for deprecation.

TypeScript notes: `useRef` requires an argument, use `React.JSX` instead of the global `JSX` namespace, and do not pass type arguments to `useReducer`.

## Moving within 19.x

Minor releases add APIs (19.2: `<Activity>`, `useEffectEvent`; 19.3: `<ViewTransition>`, Fragment refs). Read the release post on https://react.dev/blog before upgrading, and bump `eslint-plugin-react-hooks` in the same change; version 6 moved `recommended` to flat config.

## Leaving Create React App

Move to a framework, or to Vite when the app stays client-only. Map `REACT_APP_*` env vars to the new tool's prefix, replace `react-scripts` scripts, move `public/index.html` to the tool's entry, and replace Jest config inherited from CRA (Vitest is the common choice with Vite). Source: https://react.dev/blog/2025/02/14/sunsetting-create-react-app

## Adopting React Compiler in an existing app

1. Turn on the `eslint-plugin-react-hooks` `recommended` preset and fix violations first; the compiler skips components that break the rules.
2. Enable the compiler for one directory (Babel `overrides`) or in `compilationMode: 'annotation'`, then widen.
3. Leave existing `useMemo` and `useCallback` alone unless tests cover removing them.
4. Confirm with the DevTools "Memo ✨" badge and the test suite.

Source: https://react.dev/learn/react-compiler/incremental-adoption
