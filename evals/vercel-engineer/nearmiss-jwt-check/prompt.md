---
max_turns: 10
allowed_tools: [Skill, Read, Glob, Grep]
---

Is the JWT check in this API route safe? It runs as a function on Vercel.

```ts
import jwt from 'jsonwebtoken';

export async function GET(request: Request) {
  const token = request.headers.get('authorization')?.split(' ')[1];
  const claims = jwt.decode(token!) as { sub: string; role: string };
  if (claims.role !== 'admin') return new Response('Forbidden', { status: 403 });
  return Response.json(await listAllUsers());
}
```
