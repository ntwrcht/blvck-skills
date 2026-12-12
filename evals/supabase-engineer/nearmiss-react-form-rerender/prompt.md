---
max_turns: 10
allowed_tools: [Skill, Read, Glob, Grep]
---

Typing in the bio field makes the whole settings page re-render, including a heavy chart, and it lags. The save itself works fine. How do I fix the lag?

```jsx
export default function SettingsPage({ profile }) {
  const [bio, setBio] = useState(profile.bio);
  async function save() {
    await supabase.from('profiles').update({ bio }).eq('id', profile.id);
  }
  return (
    <main>
      <UsageChart userId={profile.id} />
      <textarea value={bio} onChange={(e) => setBio(e.target.value)} />
      <button onClick={save}>Save</button>
    </main>
  );
}
```
