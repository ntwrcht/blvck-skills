---
type: llm
---

The answer explains that 300 s is the default duration and that Pro can raise it to 800 s with `maxDuration` (route segment config or `functions` in the Vercel config). It rejects the edge runtime suggestion on current grounds: Vercel recommends migrating from the Edge runtime to Node.js (Next.js 16.3 drops `runtime = 'edge'`), and Edge would not make CPU-heavy PDF work run longer or faster. For jobs that can outgrow any function limit it recommends moving the work off the request, to Workflow (durable steps) or Queues, returning quickly and letting the client poll or be notified.
