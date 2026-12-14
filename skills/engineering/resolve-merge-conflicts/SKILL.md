---
name: resolve-merge-conflicts
description: "Resolves an in-progress git merge, rebase, or cherry-pick conflict from the recorded intent behind each side, runs the project's checks, and completes the operation. Use when git stopped with conflict markers, `git status` lists unmerged paths, or a rebase or cherry-pick is paused on a conflict."
---

# Resolve Merge Conflicts

Resolve each conflict by choosing between two intents, read from the history, instead of between two blocks of text.

## When to Use

Use this skill when git has already stopped on a conflict it could not resolve itself: a `git merge`, `git rebase`, `git pull`, or `git cherry-pick` left conflict markers or unmerged paths in the working tree. Scope is the conflict in front of you; the skill starts when git stalls and ends on a clean tree with the operation finished.

## When Not to Use

- **The merge finished, and the result now misbehaves.** Use `debug`. That is a diagnosis problem: the conflict is gone and only the symptom is left.
- **The question is whether the incoming branch should land at all.** Use `scrutinize` to review it first. This skill assumes the merge is going to happen.
- **The user wants to back out.** Run the `--abort` they asked for. Deciding not to merge happens before this skill, never inside its loop.

## Artifacts

- Produces: the resolved files and the commit that concludes the merge, rebase, or cherry-pick; no document
- Consumes: the conflicting commits, their pull requests and linked issues, `.context/engineering.md` (if present, for the project's check commands)

## Core Rule

You cannot preserve an intent you have not read. Read why each side changed the code before editing a hunk; never pick a side, by flag (`--ours`, `--theirs`) or by deleting a block, before reading its sources.

## Workflow

1. **See the current state.** Run `git status` to name the operation in progress and list the unmerged paths. In a rebase, "ours" is the branch being rebased onto and "theirs" is your commit being replayed, the reverse of a merge. Get it right before reading any hunk.

2. **Find the primary sources for each conflict.** Read the commits that touched each conflicting region on both sides (`git log --merge -p -- <file>` during a merge, the stopped commit during a rebase). Follow each commit to its pull request and the issue or ticket behind it. Quote these sources in your notes: a resolution justified only by the diff has skipped this step. If a side has no pull request or issue, its commit message is the source; say so in the report.

3. **Resolve each hunk.**
   - Preserve both intents wherever they are compatible.
   - Where they are not, keep the side that matches the operation's goal and write down what was dropped and why. The goal is the user's request, else the pull request being landed; if neither settles it, ask the user before choosing.
   - Add no behaviour that was on neither branch to make the clash disappear.
   - Regenerate lockfiles and generated files with the project's own tool instead of hand-merging them.
   - Take a whole file from one side only when the sources show that side replaces the other's change entirely.
   - Never run `--abort`. Always resolve.

4. **Run the project's automated checks.** Find them in `.context/engineering.md`, the package scripts, the Makefile, or the CI config. Run typecheck, then tests, then format or lint. Fix anything the merge broke. A failure in code neither side touched is pre-existing: report it instead of fixing it here.

5. **Finish the operation.** Stage every resolved file and confirm no conflict markers remain (`git diff --check`). Continue without opening an editor:
   - Merge: `git commit --no-edit`
   - Rebase: `GIT_EDITOR=true git rebase --continue`, then repeat steps 1 to 5 at every stop until all commits are replayed
   - Cherry-pick: `GIT_EDITOR=true git cherry-pick --continue`

   Stop after the final commit; pushing is the user's call.

6. **Report.** For each conflicting hunk, name the two intents and the source that showed each, what the resolution kept, and any trade-off. List the checks run and their results.

## Done When

- Every hunk keeps both sides' behaviour, or carries a note naming what was dropped and why.
- The result contains nothing that was on neither branch.
- Typecheck, tests, and format ran green before the final commit.
- The tree is clean and the operation is complete, including every remaining commit of a multi-commit rebase.

## Next Step

The user accepting the reported resolutions, with checks green, is the approval gate.

- **If approved:** the operation is complete. When the merged branch still needs a review before it is pushed or opened as a pull request, hand off to `scrutinize` on the merged result.
- **If not approved:** when the user rejects a trade-off, revise that hunk in place and rerun the checks. When a check fails and neither side's intent explains why, hand off to `debug`.

---

_Adapted from the `resolving-merge-conflicts` skill in `mattpocock-skills`, MIT-licensed © 2026 Matt Pocock._
