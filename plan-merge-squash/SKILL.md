---
name: plan-merge-squash
description: Squash-merge a feature or fix branch into main while excluding the infra directories (fix/, plan/) — they stay versioned and updated on the branch, and on main they are absent from both git and the filesystem. Use when the user asks to squash-merge a branch, merge into main, or close out a fix/ or plan/ branch. Use ONLY for squash merges where infra dirs must be kept out of main.
disable-model-invocation: true
---

# Merge Squash

Squash the current branch into `main`, excluding the infra directories (`fix/`, `plan/`). They stay versioned and updated on the branch; on main they never appear — not in git, not on the filesystem.

## Do this

1. **Check out the branch to squash** — the script uses the current branch; there is no branch argument. If you are on `main` or detached, switch first.
2. **Check the branch state.** If anything is uncommitted (especially infra-dir content, which must be versioned *there*), ask the user how to handle it — commit, stash, or discard — before running; uncommitted files block the run.
3. **Compose the commit message.** It is the migration point for anything worth keeping from the infra docs: durable facts, provenance, decisions code comments don't carry. Include the squashed commit list: `git log main..HEAD --oneline`.
4. **Run the script:**

   ```
   $BASE/scripts/merge-squash.sh -m "<message>"
   ```

   Omit `-m` to stop after staging so the result can be reviewed first. Pass dirs explicitly (`merge-squash.sh fix plan`) only if auto-detection is wrong.
5. **If it refuses, read the reason it prints, fix it, re-run.** Never bypass a refusal (no force, no manual `rm -rf`). If the reason needs a judgment call (e.g. the dir is also tracked on main), ask the user instead of deciding.
6. **Verify and report:**

   ```
   git ls-tree --name-only main -- fix plan      # must be empty
   git ls-tree --name-only <branch> -- fix plan  # must still be there on the branch
   ```

The script enforces every safety check itself (clean worktree, no clobbering of untracked files, no deletion of local notes, conflict pre-check before touching main, invariants above) — you do not need to re-check any of it; just obey its output.
