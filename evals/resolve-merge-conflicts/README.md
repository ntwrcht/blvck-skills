# resolve-merge-conflicts evals

| Case type | Cases | What it proves |
| :--- | :--- | :--- |
| Trigger | `trigger-rebase-paused`, `trigger-merge-unmerged-paths`, `trigger-cherry-pick-hotfix` | The skill fires when git stops on a merge, rebase, or cherry-pick conflict |
| Near-miss | `nearmiss-merged-now-broken`, `nearmiss-review-before-merge`, `nearmiss-abort-merge` | The skill stays quiet for `debug`, `scrutinize`, and abort requests |
| Output | `output-rebase-tax-rounding` | A pasted conflict is resolved with both intents kept |

## Limit of the output case

The output case passes without the skill too: plain Claude scored 3 of 3 on 2026-12-14, and the skill fired in only some runs. When the conflict and both commit messages are pasted into the prompt, the model resolves it well on its own.

The skill's steps matter in a live repository with a shell: tracing each side to its pull request, running the project's checks before the commit, and finishing every commit of a rebase. The eval sandbox has no repository and no shell, so none of these cases tests that. Read a passing output case as a regression guard, not as proof the skill adds value.
