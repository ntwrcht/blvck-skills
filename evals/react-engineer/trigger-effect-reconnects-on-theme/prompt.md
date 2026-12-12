---
max_turns: 10
allowed_tools: [Skill, Read, Glob, Grep]
---

Every time the user switches dark mode, our chat room disconnects and reconnects. We're on React 19.2. The linter complains if I take `theme` out of the deps array. What's the right fix?

```jsx
function ChatRoom({ roomId, theme }) {
  useEffect(() => {
    const connection = createConnection(serverUrl, roomId);
    connection.on('connected', () => {
      showNotification('Connected!', theme);
    });
    connection.connect();
    return () => connection.disconnect();
  }, [roomId, theme]);

  return <h1>Welcome to the {roomId} room!</h1>;
}
```
