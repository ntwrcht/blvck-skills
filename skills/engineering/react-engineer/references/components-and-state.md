# Components and State

## Build order

Follow Thinking in React for new UI: split it into single-responsibility components, build a static version with props only, find the minimal state, place each piece of state in the closest common parent of the components that use it, then pass setters down for changes flowing back up. A value is not state if it never changes, arrives from a parent, or can be computed from other state or props. Source: https://react.dev/learn/thinking-in-react

## State structure

| Rule | Wrong | Right |
|---|---|---|
| Don't store what you can compute | `fullName` in `useState` synced by an Effect | `const fullName = first + ' ' + last` |
| Replace contradictory booleans with one status | `isSending` and `isSent` both true | `status: 'typing' \| 'sending' \| 'sent'` |
| Group state that always changes together | separate `x` and `y` | `position: { x, y }` |
| Store IDs, not copies of selected objects | `selectedItem` goes stale after an edit | `selectedId`, then look the item up |
| Flatten deep nesting | updating a tree three levels down | a map keyed by ID with child ID lists |
| Don't mirror props in state | `useState(color)` ignores later prop changes | use the prop, or name it `initialColor` if ignoring updates is intended |

Source: https://react.dev/learn/choosing-the-state-structure

## One owner per piece of state

Lift state to the closest common parent instead of syncing copies between siblings. Source: https://react.dev/learn/sharing-state-between-components

## Component identity and resetting state

1. Declare every component at module top level. A component defined inside another is a new type on each render, so its subtree remounts and loses state. The `static-components` lint flags it.
2. State belongs to a position in the tree. To reset a subtree on purpose, change its `key`: `<Chat key={contact.id} contact={contact} />`. To keep state, keep the tree structure the same.

Source: https://react.dev/learn/preserving-and-resetting-state

## Reducers

Use `useReducer` when many handlers update the same state in similar ways, or when update bugs keep recurring. Reducers are pure (no requests, timers, or mutation; Strict Mode calls them twice). Name actions after what the user did (`'reset_form'`), not the field they set. Source: https://react.dev/learn/extracting-state-logic-into-a-reducer

## Context

1. Before context, try passing props, then passing JSX as `children`. Use context for data many distant components need: theme, current user, routing, reducer state.
2. In React 19, provide it with `<ThemeContext value={theme}>`. `<ThemeContext.Provider>` still works and is planned for deprecation.
3. For app-wide reducer state, put `state` and `dispatch` in two contexts, keep the reducer and a `TasksProvider` in one file, and export `useTasks()` and `useTasksDispatch()`.

Sources: https://react.dev/learn/passing-data-deeply-with-context, https://react.dev/learn/scaling-up-with-reducer-and-context

## Lists

1. Use stable keys from the data (database IDs). For items created on the client, generate the key once at creation (`crypto.randomUUID()` or a counter).
2. Never use `Math.random()` or `useId()` as a key, or the index for lists that can reorder, insert, or delete.
3. Keys must be unique among siblings; `key` is not passed as a prop. Use `<Fragment key={id}>` when one item renders several elements.

Sources: https://react.dev/learn/rendering-lists, https://react.dev/reference/react/useId

## Conditional rendering

Never put a number on the left of `&&`: `count && <Badge />` renders `0`. Write `count > 0 && <Badge />`. Source: https://react.dev/learn/conditional-rendering
