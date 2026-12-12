---
max_turns: 10
allowed_tools: [Skill, Read, Glob, Grep]
---

Review this component before I merge. We're on React 19 with eslint-plugin-react-hooks 6, but CI lint is currently turned off.

```jsx
import { useEffect, useRef, useState } from 'react';

export default function Dashboard({ user, widgets }) {
  const [greeting, setGreeting] = useState('');
  const renders = useRef(0);
  renders.current++;

  useEffect(() => {
    setGreeting(`Hello, ${user.firstName} ${user.lastName}`);
  }, [user]);

  function Widget({ data }) {
    return <section className="widget">{data.title}</section>;
  }

  const sessionId = Math.random().toString(36).slice(2);

  useEffect(() => {
    window.addEventListener('resize', () => console.log('resize', sessionId));
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  return (
    <main data-session={sessionId}>
      <h1>{greeting}</h1>
      <p>Rendered {renders.current} times</p>
      {widgets.length && widgets.map((w) => <Widget key={w.id} data={w} />)}
    </main>
  );
}
```
