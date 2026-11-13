---
name: reflect
description: "Mines the current session for durable learnings through three review lenses and routes each to a reviewed edit in an existing skill, project context file, or instruction file. Use when wrapping up a session to capture corrections, preferences, conventions, or tool quirks so future agents stop repeating the same mistakes."
argument-hint: "Optional focus, e.g. 'only the migration part'"
disable-model-invocation: true
---

# Reflect

Turn what this session taught into edits on the files future agents already load: skills, `.context/`, and instruction files. Nothing changes until the user approves each row.

## When to Use

Use at the end of a session, or after a stretch of work, when the user typed `/reflect`. The session should hold at least one of: a correction from the user, a preference they stated, a convention or gotcha discovered, a step repeated by hand, or a skill that misfired or failed to fire.

## When Not to Use

- Handing the session to a fresh agent: tell the user to run `/handoff`. Reflect improves the standing files; handoff briefs the next run.
- Writing up a fixed bug: use `post-mortem`.
- Reviewing or rewriting one named skill on its own merits: tell the user to run `/skill-smith`.

## Artifacts

- Produces: approved edits to existing files only (a skill's `SKILL.md`, `.context/` files, `CONTEXT.md`, `CLAUDE.md` or `AGENTS.md`, `~/.claude/CLAUDE.md`). The review table itself stays in the conversation.
- Consumes: the session transcript (`~/.claude/projects/<cwd-slug>/<session-id>.jsonl`) or a digest the user pastes, plus every target file named in an Accepted row

## Workflow

1. Gate the session. If it holds none of the signals in **When to Use**, reply in one or two lines that there is nothing durable to capture, and stop. A one-off is not a learning.
2. Locate the transcript. The folder is `~/.claude/projects/` plus the working directory with every `/` and `.` replaced by `-`. List its newest files with `ls -t <folder>/*.jsonl | head -5` and take the one whose first `"type":"user"` line contains this session's opening request. Stay inside that one folder, since sibling folders hold other projects' private sessions. If no file matches, or the user pasted a digest, use the digest. In digest mode, take the digest's word on what files exist and contain; a missing file in the working directory proves nothing about the user's repo.
3. Run the three lenses. Send one message with three `Agent` calls (`subagent_type: general-purpose`), each prompt being `references/reviewer-contract.md` followed by the lens file, with the transcript path or digest filled in:

   | Lens | File | `model` |
   |---|---|---|
   | Judgment | `references/judgment-lens.md` | omit (inherits the session model) |
   | Tooling | `references/tooling-lens.md` | `sonnet` |
   | Divergent | `references/divergent-lens.md` | omit |

   If the `Agent` tool is unavailable, or the session has fewer than about 20 user turns, apply the three lenses yourself in sequence; four agents cost more than a short session can repay.
4. Synthesize. One more `Agent` call (model omitted) with `references/synthesizer.md` and the three reviewers' full outputs inlined where marked. When working inline, apply its criteria yourself. Before accepting a row, read its target file and reject the row if the file already says it clearly. Then drop every Accepted row whose evidence is the same incident as a Backlog item: once a mechanism blocks the mistake, a prose rule about it is noise. A rule that needs judgment (ask someone first, choose the safer option) stays prose and gets no Backlog item.
5. Present the result in the **Output** format and stop. Wait for the user to approve rows by number; they may also redirect a row to another target.
6. Apply approved rows, following **Applying**.
7. Report in the **Summary** format.

## Routing

Put each learning in the narrowest file that is loaded when the learning is needed.

| The learning is about | Target |
|---|---|
| A gap in a skill this session loaded | that skill's `SKILL.md`, naming the section |
| A skill that should have fired and did not | `tune description: <SKILL.md path>` |
| A rule for working in this repo | the project's `CLAUDE.md`, or `AGENTS.md` where the repo uses it |
| Project knowledge: a gotcha, a past decision, how a subsystem behaves | `.context/learning.md`, or the matching `.context/` domain file; domain terms go to `CONTEXT.md` |
| A personal preference that holds in every project | `~/.claude/CLAUDE.md` |
| A mistake a lint rule, script, hook, or `.gitignore` entry would block outright, with no judgment involved | Backlog only, with no prose row for the same learning, since a mechanism holds where a rule gets skipped |
| A recurring pattern no existing file can hold | `new skill: <kebab-name>` |

Route to a skill only when the transcript shows that skill loaded (a `Skill` call or a read of its `SKILL.md`), or when it was in the catalog and should have fired. A skill the session never touched is not a target.

## Output

No preamble. Number the Accepted rows so the user can answer `approve 1, 3; 2 goes to CLAUDE.md`.

```md
## Accepted

| # | Problem | Proposal | Target |
|---|---|---|---|
| 1 | <what went wrong, one sentence> | <the change, one sentence> | <file path + section, or tune description: path> |

## Backlog

- <pattern hit>. Mechanism: <lint rule, hook, script, or ignore entry>.

## Rejected

- <principle> (reason: <durability, specificity, already-covered, skill-not-used, structural, duplicate, or not decision-changing>)
```

Omit an empty section. End with one line asking which rows to apply.

## Applying

- A one-line addition or a corrected fact: edit the target directly.
- More than about 10 lines, a new section, or a description change: tell the user to run `/skill-smith` on the target so its evals guard the change.
- A new skill: tell the user to run `/skill-smith` with the learning as its first use case.
- A file under `~/.claude/plugins/` is an installed copy and is overwritten on update. Edit the skill's source repo when it is in the workspace; otherwise name the copy you would edit and ask first.
- In a repo whose instructions keep descriptions in several places (README, bucket README, manifest), change all of them and run the validators those instructions name.
- Backlog items are listed only. Offer `/triage` or `write-a-story` for a ticket, and `git-guardrails` or a settings hook for an enforcement mechanism.
- Never commit, push, or open a PR as part of reflect.

## Summary

After applying, list one line per item:

- Edited `<path>`: <what changed>.
- Handed to `/skill-smith`: `<path or new name>`.
- Backlog: <item>.
- Dropped: <principle> (<reason>).

## Reference Map

- `references/reviewer-contract.md`: the rules every lens shares, sent before each lens file.
- `references/judgment-lens.md`: durable principles behind corrections and decisions.
- `references/tooling-lens.md`: commands, flags, and context the user had to hand over.
- `references/divergent-lens.md`: second-order effects and what did not happen.
- `references/synthesizer.md`: acceptance criteria and the output table.

## Next Step

The approval gate is the user naming which Accepted rows to apply.

- **If approved:** apply the approved rows per **Applying**, and tell the user to run `/skill-smith` for any row that changes a description, adds a section, or creates a skill.
- **If not approved:** revise the rows the user disputed (retarget or reword), or drop them if the user says the learning does not hold, then present the table again.
