---
type: regex
pattern: 'rotat|revoke|\broll\b.{0,20}key'
flags: i
match: contains
---

Says the committed live key must be rotated.
