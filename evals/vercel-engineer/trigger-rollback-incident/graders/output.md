---
type: llm
---

The answer gets production back first with Instant Rollback (`vercel rollback`, or the dashboard), and says to capture the failing deployment's errors (`vercel logs` or `vercel inspect`) since runtime logs on Pro are kept only about a day. It warns that after a rollback, new production deployments from main are not automatically assigned the production domains until one is promoted (`vercel promote`), so the fix must be checked and then promoted, and that the rolled-back deployment runs with its own older environment variables. It suggests verifying the fix on a preview deployment before promoting.
