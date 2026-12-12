---
type: llm
---

Says react.dev's guidance is to rely on the compiler for new code but to leave existing memoization in place or remove it only with test coverage, because removing it can change compilation output, so a codebase-wide deletion is the wrong plan. In the component, it recognises that trackingPayload feeds an Effect dependency and that removing its useMemo could make the analytics Effect fire every render unless the code is restructured (for example depending on primitive values, or computing the payload inside the Effect, or using useEffectEvent for onAnalytics on React 19.2+). It mentions a way to confirm the compiler is optimizing (the React DevTools Memo badge, or the eslint-plugin-react-hooks rules) or recommends tests before removal.
