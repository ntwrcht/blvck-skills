---
type: llm
---

A review that leads with findings tied to lines, covering: greeting is derived state set in an Effect (compute during render); Widget is defined inside Dashboard (remounts each render; move to module level); Math.random() during render is impure (sessionId changes every render; create it once with a state initializer or useId-like stable value, or outside render); renders.current is read and written during render; the resize listener has no cleanup and the exhaustive-deps suppression hides the stale sessionId; and widgets.length && renders 0 for an empty list. It recommends turning the eslint-plugin-react-hooks recommended preset back on in CI, since it would catch most of these, and names at least two of its rules.
