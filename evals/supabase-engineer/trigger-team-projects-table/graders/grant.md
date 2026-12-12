---
type: regex
pattern: 'grant[^;]*\bto\s+[^;]*\b(anon|authenticated)\b'
flags: i
match: contains
---

Grants table privileges explicitly, required since new public tables stopped being exposed automatically.
