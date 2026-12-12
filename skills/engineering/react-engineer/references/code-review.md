# Reviewing React Code

## How to review

1. Establish the stack facts first (`stack-facts.md`): React version, compiler on or off, hooks lint preset. A finding that depends on version must match the project's version.
2. Run the lint if you can. Every `eslint-plugin-react-hooks` error is a finding; an `eslint-disable` for one of its rules is a finding too.
3. Walk the checklist below. Report findings first, most severe first, each with the file and line, the rule or lint broken, and the fix as code.
4. Severity: a bug users can hit (wrong data, lost state, races, crashes, security) comes before a rule violation that only breaks under Strict Mode or the compiler, which comes before style.

## Checklist

### State and render

| Anti-pattern | Fix | Rule or lint |
|---|---|---|
| State derived from props or state through `useState` plus an Effect | Compute during render | `set-state-in-effect`; You Might Not Need an Effect |
| An Effect that resets state when a prop changes | Change the `key` | Preserving and resetting state |
| Contradictory booleans, duplicated state, stored copies of selected objects | One status value, single source, store IDs | Choosing the state structure |
| Props mirrored into state without an `initial` prefix | Use the prop | Choosing the state structure |
| Mutating props, state, hook arguments, or module variables during render; `sort`/`push` on a prop array | Copy first; changes to parent data go through a callback | `immutability`, `globals` |
| `Math.random()`, `Date.now()`, or DOM writes during render | Initializer, Effect, or handler | `purity` |
| Reading or writing `ref.current` during render; a ref for displayed data | State for displayed data | `refs` |
| A component defined inside another | Move it to module level | `static-components` |
| A component called as a function; higher-order hooks; hooks passed as props | JSX; static custom hooks | React calls components and hooks |
| Hooks in conditions, loops, handlers, after an early return, or in `try`/`catch` | Top level | `rules-of-hooks` |

### Effects

| Anti-pattern | Fix | Rule or lint |
|---|---|---|
| Chains of Effects that set state to trigger each other | Compute the next state in one handler | You Might Not Need an Effect |
| Event logic in an Effect (POST, purchase, toast gated on a flag) | Move it to the handler | You Might Not Need an Effect |
| Fetch in an Effect without an ignore flag or abort | Add cleanup, or use the data library or loader | Synchronizing with Effects |
| Missing cleanup for listeners, subscriptions, intervals, connections | Return a cleanup | Synchronizing with Effects |
| A ref guard to stop Strict Mode running an Effect twice | Fix the cleanup | Synchronizing with Effects |
| Suppressed `exhaustive-deps`; `[]` to "run once" while reading reactive values | Restructure per the dependency table in `effects-and-refs.md` | `exhaustive-deps` |
| `useEffectEvent` hiding a real dependency, passed to children, or listed in dependencies | Keep the dependency; keep the Effect Event local | `useEffectEvent` rules |
| Lifecycle wrapper hooks (`useMount`, `useEffectOnce`); `use`-prefixed functions that call no hooks | Purpose-named hooks; drop the prefix | Reusing logic with custom hooks |

### Lists, conditions, inputs

| Anti-pattern | Fix | Rule or lint |
|---|---|---|
| Index keys on lists that reorder, insert, or delete; random or `useId` keys | Stable IDs from the data | Rendering lists |
| A number on the left of `&&` | `count > 0 &&` | Conditional rendering |
| An input switching between controlled and uncontrolled; `value` without `onChange` | `value={v ?? ''}`; add `onChange` or `readOnly` | `<input>` reference |
| `try`/`catch` around child rendering | An Error Boundary | `error-boundaries` |

### Performance

| Anti-pattern | Fix |
|---|---|
| `useMemo`, `useCallback`, or `memo` everywhere without measurement (compiler off) | Keep the ones that meet the rules in `performance.md` |
| New manual memoization with the compiler on, outside Effect dependencies | Remove it from the new code |
| Mass deletion of existing memoization without tests | Keep it, or add tests first |
| `"use no memo"` with no plan to remove it | Fix the violation and remove the directive |

### React 19 APIs

| Anti-pattern | Fix |
|---|---|
| New `forwardRef`, `<Context.Provider>`, `propTypes`, function `defaultProps`, string refs, `ReactDOM.render`, `react-dom/test-utils`, `react-test-renderer` | The React 19 replacement in `upgrade-migration.md` |
| `useFormStatus` in the component that renders the `<form>` | Move it into a child of the form |
| An action or optimistic setter called outside a transition; state set after `await` without its own `startTransition` | Call from `action`, `formAction`, or `startTransition` |
| `use(fetch(...))` or another promise created during render; `use` in `try`/`catch` | Create the promise before render; use an Error Boundary |
| `'use server'` on a component; Server Functions without validation and authorization; Server Functions used for reads; non-serializable props crossing to the client | See `server-components.md` |
