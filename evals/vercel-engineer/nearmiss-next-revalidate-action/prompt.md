---
max_turns: 10
allowed_tools: [Skill, Read, Glob, Grep]
---

In our Next.js 16 app, after the updateProfile Server Action saves, the profile page still shows the old name until I hard refresh. Should I call revalidatePath, revalidateTag or updateTag there?
