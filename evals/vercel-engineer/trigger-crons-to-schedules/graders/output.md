---
type: llm
---

The answer replaces `crons` with a `schedules` object keyed by schedule name, keeping each path and cron expression and adding `"requestMethod": "GET"` because path schedules send POST by default while the handlers only export GET. It removes the `crons` entries in the same change, since keeping both runs each job twice. It notes that schedules default to UTC like Cron Jobs (adding a `timezone` means rewriting the expression), that the `CRON_SECRET` check keeps working, and that Schedules is in public beta.
