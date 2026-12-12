---
max_turns: 10
allowed_tools: [Skill, Read, Glob, Grep]
---

Write Firestore security rules so each signed-in user can only read and write documents in users/{userId}/notes where userId matches their Firebase Auth uid.
