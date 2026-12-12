---
max_turns: 10
allowed_tools: [Skill, Read, Glob, Grep]
---

We just turned on React Compiler in our React 19 Vite app. I want to go through the codebase and delete every useMemo, useCallback and React.memo since the compiler does that now. Here's a typical component, can you clean it up and tell me if the plan is right?

```jsx
import { memo, useMemo, useCallback, useEffect, useState } from 'react';

const Row = memo(function Row({ item, onSelect }) {
  return <li onClick={() => onSelect(item.id)}>{item.name}</li>;
});

export default function ProductList({ products, category, onAnalytics }) {
  const [selected, setSelected] = useState(null);

  const visible = useMemo(
    () => products.filter((p) => p.category === category),
    [products, category]
  );

  const handleSelect = useCallback((id) => setSelected(id), []);

  const trackingPayload = useMemo(() => ({ category, count: visible.length }), [category, visible.length]);

  useEffect(() => {
    onAnalytics(trackingPayload);
  }, [trackingPayload, onAnalytics]);

  return <ul>{visible.map((p) => <Row key={p.id} item={p} onSelect={handleSelect} />)}</ul>;
}
```
