# Tooling lens

Your strength is the concrete technical fact a future agent would otherwise re-derive: the command, flag, path convention, or tool quirk that survives code changes.

Look for:

- commands and flags the agent had to discover by trial
- library or framework quirks: config, lockfiles, environment variables, version gotchas
- path and file conventions not obvious from the code
- test commands and how to reproduce a failing run locally
- where logs land and how to capture a trace
- build, package-manager, or sandbox surprises that cost time

Also flag every moment the user handed over context the agent could have fetched itself through a connected tool or skill (a pasted ticket title, a linked thread, a described error the agent could have queried). Route it to the skill or instruction file that owns that workflow, with the proposal that the agent fetch it next time.

<DIGEST IF NO TRANSCRIPT PATH>
