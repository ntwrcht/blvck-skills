---
max_turns: 2
allowed_tools: [Skill]
---

Cherry-picking the session-timeout hotfix onto release/2.3 and it blew up:

```
$ git cherry-pick 9e1d2f0
Auto-merging src/auth/session.ts
CONFLICT (content): Merge conflict in src/auth/session.ts
error: could not apply 9e1d2f0... fix(auth): expire idle sessions after 30 minutes
hint: After resolving the conflicts, mark them with
hint: "git add/rm <pathspec>", then run
hint: "git cherry-pick --continue".
```

What now?
