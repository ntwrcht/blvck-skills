---
type: regex
pattern: 'race|atomic|concurren|for update|rpc|single (sql )?statement|transaction'
flags: i
match: contains
---

Flags the read-modify-write race on the balance.
