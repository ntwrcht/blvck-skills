---
type: regex
pattern: 'idempot|double.?charg|duplicate'
flags: i
match: contains
---

Flags that cron runs can repeat and charges must be idempotent.
