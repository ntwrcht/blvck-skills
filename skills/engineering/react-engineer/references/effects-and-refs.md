# Effects, Refs, and Custom Hooks

## When not to use an Effect

An Effect synchronizes with a system outside React: the network, a browser API, a third-party widget, a subscription. If code runs because the user did something, it belongs in the event handler. If a value can be computed during render, it needs no Effect. Source: https://react.dev/learn/you-might-not-need-an-effect

| Situation | Instead of an Effect |
|---|---|
| Derived value | Compute it during render |
| Expensive derived value | `useMemo`, only when measured slow (and not needed with React Compiler) |
| Reset all state when a prop changes | Change the `key` |
| Adjust part of the state on a prop change | Store an ID and derive the rest; last resort, set state during render behind a `prevX` check |
| Logic shared by two handlers | A plain function both handlers call |
| POST or purchase on a user action | Do it in the handler |
| Chain of Effects setting state | Compute all the next state in one handler |
| Notify the parent of a change | Call `onChange` in the same handler, or make the component controlled |
| Child fetches data for its parent | Fetch in the parent and pass it down |
| Subscribe to an external store | `useSyncExternalStore` |
| One-time app initialization | Module-level code, or a top-level `didInit` guard |

The `set-state-in-effect` lint flags synchronous `setState` in an Effect body used to copy or derive data. Storing a measurement read from a ref (for example in `useLayoutEffect`) is allowed. Source: https://react.dev/reference/eslint-plugin-react-hooks/lints/set-state-in-effect

## Cleanup

Return a cleanup that undoes every setup: disconnect, unsubscribe, `removeEventListener`, clear timers, ignore stale responses. Strict Mode runs setup, cleanup, setup in development to prove the cleanup works. Never put purchases or other real-world POSTs in an Effect, and never use a ref to stop it running twice. Source: https://react.dev/learn/synchronizing-with-effects

## Fetching in an Effect

If you must fetch in an Effect, ignore responses that arrive after the inputs changed:

```js
useEffect(() => {
  let ignore = false;
  fetchResults(query).then((data) => {
    if (!ignore) setResults(data);
  });
  return () => {
    ignore = true;
  };
}, [query]);
```

An `AbortController` aborted in the cleanup also works and cancels the request. Prefer the framework's or router's data loading, or a client cache such as TanStack Query or SWR, which handle races, caching, and waterfalls. See `data-and-transitions.md`. Source: https://react.dev/learn/you-might-not-need-an-effect

## Dependencies

1. List every reactive value the Effect reads: props, state, and anything computed from them in the component body. Setters and ref objects may be omitted; `ref.current` and mutable globals cannot be dependencies.
2. Give each Effect one synchronization job. Split unrelated logic (logging and connecting) into separate Effects.
3. Never suppress `exhaustive-deps`. Change the code instead:

| Problem | Fix |
|---|---|
| The logic belongs to a user action | Move it to the event handler |
| The Effect reads state only to compute the next state | Use an updater: `setMessages((m) => [...m, msg])` |
| An object or function dependency is new every render | Move it outside the component, or create it inside the Effect |
| An object arrives from props | Depend on its primitive fields |
| A value must be read but must not re-trigger the Effect | Use an Effect Event |

Sources: https://react.dev/learn/lifecycle-of-reactive-effects, https://react.dev/learn/removing-effect-dependencies

## `useEffectEvent` (React 19.2)

Use it to read the latest props or state from inside an Effect without making them dependencies, for logic that is an event fired by the Effect:

```js
function ChatRoom({ roomId, theme }) {
  const onConnected = useEffectEvent(() => {
    showNotification('Connected!', theme); // reads the latest theme
  });

  useEffect(() => {
    const connection = createConnection(roomId);
    connection.on('connected', () => onConnected());
    connection.connect();
    return () => connection.disconnect();
  }, [roomId]); // a theme change no longer reconnects
}
```

- Call it only from Effects or other Effect Events, and declare it next to the Effect that uses it.
- Never pass it to other components or hooks, and never list it in dependencies.
- Never use it to hide a dependency that should re-run the Effect. If `roomId` changing must reconnect, `roomId` stays a dependency.
- Before 19.2 it does not exist; restructure with the table above instead.

Source: https://react.dev/reference/react/useEffectEvent

## Refs

1. Use a ref for values that do not affect what is rendered (timeout IDs, DOM nodes). Anything shown on screen is state.
2. Do not read or write `ref.current` during render, except lazy initialization: `if (ref.current === null) ref.current = new Player()`. The `refs` lint flags it.
3. Use DOM refs for non-destructive work only: focus, scroll, measure, browser APIs. Never remove or modify nodes React manages.
4. In React 19, take `ref` as a prop: `function MyInput({ ref, ...props }) { return <input ref={ref} {...props} />; }`. Do not add `forwardRef` to new code. Use `useImperativeHandle` to expose a smaller API.
5. For a list of refs, use a ref callback that returns a cleanup function instead of calling `useRef` in a loop.
6. In React 19.3, `<Fragment ref>` gives access to a group of children without a wrapper element.
7. Use `flushSync` only when you must read the DOM right after a state update, such as scrolling to a just-added item.

Sources: https://react.dev/learn/referencing-values-with-refs, https://react.dev/learn/manipulating-the-dom-with-refs, https://react.dev/blog/2026/09/09/react-19-3

## Custom hooks

1. Start a name with `use` only when the function calls hooks. A `useSorted` that calls none is `getSorted`.
2. Custom hooks share logic, not state; each call has its own state.
3. Name hooks for concrete purposes (`useChatRoom`, `useOnlineStatus`), not lifecycles (`useMount`, `useEffectOnce`), because the lint only checks direct `useEffect` calls.
4. Wrap callbacks the hook receives in `useEffectEvent` inside the hook so they do not become dependencies.

Source: https://react.dev/learn/reusing-logic-with-custom-hooks
