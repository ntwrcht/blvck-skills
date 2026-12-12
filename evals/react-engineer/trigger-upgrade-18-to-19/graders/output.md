---
type: llm
---

A step-by-step upgrade plan: move to React 18.3 first and fix its warnings, update react, react-dom, and the type packages together, run the React 19 codemods, then handle removed APIs that apply here (propTypes checks are removed and defaultProps on function components is gone, so use default parameters and TypeScript or another checker; string refs in class components; ReactDOM.render replaced by createRoot). It notes that forwardRef is no longer needed because ref is a prop, and ends with how to verify (tests, StrictMode, a staged rollout).
