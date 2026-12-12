---
type: regex
pattern: '\(\s*select\s+auth\.uid\(\s*\)\s*\)'
flags: i
match: contains
---

Wraps auth.uid() in a select so it is evaluated once per statement.
