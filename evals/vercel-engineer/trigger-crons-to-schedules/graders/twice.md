---
type: regex
pattern: 'twice|double|both .{0,40}run|same (change|commit|deploy)'
flags: i
match: contains
---

Removes crons in the same change so jobs do not run twice.
