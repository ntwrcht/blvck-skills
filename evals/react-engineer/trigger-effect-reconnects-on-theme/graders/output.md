---
type: llm
---

Explains that theme is read only by the 'connected' notification, which is an event rather than part of the synchronization, and fixes it with useEffectEvent (stable in React 19.2): the notification moves into an Effect Event that reads the latest theme, the Effect depends only on roomId (and serverUrl if reactive), and the Effect Event is not listed in the dependency array. It does not suppress the exhaustive-deps lint, and it does not use a ref workaround as the main fix. It keeps the cleanup that disconnects.
