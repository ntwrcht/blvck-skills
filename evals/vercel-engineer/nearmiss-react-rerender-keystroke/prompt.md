---
max_turns: 10
allowed_tools: [Skill, Read, Glob, Grep]
---

Typing in this search box makes the whole results list re-render on every keystroke and it feels laggy. How do I fix it?

```jsx
export function Search({ items }) {
  const [query, setQuery] = useState('');
  const results = items.filter((i) => i.name.toLowerCase().includes(query.toLowerCase()));
  return (
    <>
      <input value={query} onChange={(e) => setQuery(e.target.value)} />
      <ResultList results={results} />
    </>
  );
}
```
