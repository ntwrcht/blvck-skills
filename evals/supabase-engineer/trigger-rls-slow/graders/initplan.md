---
type: regex
pattern: '\(\s*select\s+auth\.uid\(\s*\)\s*\)'
flags: i
match: contains
---

Wraps auth.uid() in a select.
