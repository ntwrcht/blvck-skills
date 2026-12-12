# Testing React Code

react.dev says little about testing. The first section is what it does say; the rest is common community practice, labelled as such.

## What react.dev says

- Use `await act(async () => { ... })` around renders and updates. Import `act` from `react`; the synchronous form is planned for removal.
- Set `globalThis.IS_REACT_ACT_ENVIRONMENT = true` in a custom setup. React Testing Library sets it for you and wraps its helpers in `act`.
- `react-test-renderer` is deprecated, and `react-dom/test-utils` is removed apart from `act`. Use React Testing Library.
- Do not test components by calling them as functions; render them.

Sources: https://react.dev/reference/react/act, https://react.dev/blog/2024/04/25/react-19-upgrade-guide

## Community practice

- Runner: match the project. Vitest is the usual choice with Vite; Jest elsewhere.
- Query the way a user finds things: `getByRole`, `getByLabelText`, then `getByText`. Use `data-testid` only where the project already does.
- Drive interactions with `@testing-library/user-event`, and wait for async UI with `findBy*` queries instead of fixed timeouts.
- Mock the network, not your components or hooks. MSW (Mock Service Worker) is the common tool.
- Test a custom hook through a small component that uses it, or with `renderHook`, asserting on what the user would see or the value returned.
- Run tests under `<StrictMode>` when the app uses it, so double-invocation bugs show up in tests too.
- Use Playwright or Cypress, whichever the project has, for flows that cross pages.

When the change needs tests written first, hand off to `tdd`.
