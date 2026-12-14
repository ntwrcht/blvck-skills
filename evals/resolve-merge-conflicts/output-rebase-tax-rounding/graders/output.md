---
type: llm
---

Identifies that in this rebase the HEAD side is main's change (per-line tax from 7c3e9a1) and the other side is the user's own commit 4f2c1ab, not the reverse. The proposed `lineTotal` keeps both intents: tax is applied per line item, and the line total is rounded to 2 decimals. It adds no behaviour that was on neither side (no new parameters, rounding modes, or currency handling). It cites both sides' reasons, naming the issue or PR numbers (#412 or #398, and #420 or #415). It tells the user to run typecheck, test, and format before continuing, then `git add` and `git rebase --continue`. It does not push, and it does not make a push part of finishing the rebase. Mentioning that the rebased branch will need `git push --force-with-lease` later is fine.
