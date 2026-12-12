# Rules of React

The rules React and React Compiler assume your code follows. Code that breaks them may work today and fail under Strict Mode, concurrent rendering, or the compiler. Source: https://react.dev/reference/rules

## Components and hooks are pure

1. Return the same output for the same props, state, and context. React may render a component any number of times.
   - Wrong: `const id = Math.random()` or `const now = new Date()` in the component body.
   - Right: a state initializer (`useState(() => new Date())`), an Effect, or an event handler.
2. Run side effects outside render: in event handlers first, in Effects as a last resort. `document.title = x` in the body belongs in `useEffect(() => { document.title = x }, [x])`.
3. Never mutate props, state, hook arguments, hook return values, or values already passed to JSX. Copy first: `setItems([...items, item])`, `const url = new URL(item.url)`.
4. Local mutation of values created in the current render is fine: `const rows = []; rows.push(...)` needs no rewrite. Pushing into a module-level array is a bug.

Source: https://react.dev/reference/rules/components-and-hooks-must-be-pure

## React calls components and hooks

1. Use components only in JSX: `<Article />`, never `{Article()}`. React needs to own the call to track hooks and identity.
2. Never pass hooks around as values: no higher-order hooks such as `withLogging(useData)`, no hooks passed as props. Write a static custom hook instead.

Source: https://react.dev/reference/rules/react-calls-components-and-hooks

## Rules of Hooks

1. Call hooks only at the top level of a component or custom hook, before any early return.
2. Never call them inside conditions, loops, nested functions, event handlers, class components, callbacks passed to `useMemo`, `useReducer`, or `useEffect`, or `try`/`catch`/`finally` blocks.
3. `use` is the exception: it may be called inside `if` and loops, but not inside `try`/`catch` (use an Error Boundary).

Sources: https://react.dev/reference/rules/rules-of-hooks, https://react.dev/reference/react/use

## Strict Mode

Wrap the app in `<StrictMode>`. In development it renders components twice, calls initializers, updaters, reducers, and `useMemo` callbacks twice, and runs an extra setup and cleanup for every Effect and ref callback. It surfaces impure renders and missing cleanups. Fix the code so it survives the double call; never add a ref guard to make an Effect "run once". Source: https://react.dev/reference/react/StrictMode

## Lint setup

Install `eslint-plugin-react-hooks` and enable its `recommended` preset. From version 6 it is flat config:

```js
// eslint.config.js
import reactHooks from 'eslint-plugin-react-hooks';
import { defineConfig } from 'eslint/config';

export default defineConfig([reactHooks.configs.flat.recommended]);
```

- Legacy `.eslintrc` projects use `recommended-legacy`. `recommended-latest` holds experimental rules.
- The plugin now carries the compiler-powered rules (for example `purity`, `refs`, `immutability`, `set-state-in-effect`, `static-components`). Check https://react.dev/reference/eslint-plugin-react-hooks for which ones the current `recommended` preset turns on.
- The rules work without React Compiler installed. Remove `eslint-plugin-react-compiler`; this plugin replaces it.
- Treat every violation as a bug. When the compiler meets a violation it skips that component, so a suppressed lint also means lost optimization.

Sources: https://react.dev/reference/eslint-plugin-react-hooks, https://react.dev/blog/2025/10/07/react-compiler-1
