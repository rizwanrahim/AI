---
name: apply-pr
description: Applies (cherry-picks or backports) only a PR's own commits into the current branch. Use when the user gives a PR number or URL and wants its changes copied, ported, or backported here.
---

# Apply PR

Apply only the PR's own commits to the current branch. Skip merge commits and unrelated history.

## Steps
1. Get the PR number from the message or URL. Get its target branch `{base}` from the user (or `gh pr view {number} --json baseRefName -q .baseRefName` for GitHub PRs if `gh` is available); ask if still unknown. For Azure DevOps PRs (no `pull/{number}/head` ref), also get the PR source branch `{source}`.
2. Run `git status --porcelain`. If not empty, stop and ask the user to commit or stash.
3. Fetch: GitHub `git fetch origin {base} pull/{number}/head`; Azure DevOps `git fetch origin {base} {source}`. Either way the PR tip is `FETCH_HEAD`.
4. List the PR's commits, oldest first, from the merge base (safe even if base was merged into the PR). PowerShell shown; adapt for other shells. If the clone is shallow (`git rev-parse --is-shallow-repository`), run `git fetch --unshallow` first: `$mb = git merge-base origin/{base} FETCH_HEAD` then `git log --no-merges --reverse --format=%H "$mb..FETCH_HEAD"`. Keep this SHA list as the PR's file/commit reference.
5. Run `$start = git rev-parse HEAD`, then apply: `git cherry-pick -x {sha1} {sha2} ...` (`-x` records the source commit). A commit that is already applied or becomes empty: `git cherry-pick --skip` and mention it.
6. No commits listed in step 4 (squash or rebase merge): find the merged commit on `origin/{base}` (`git log origin/{base} --grep "#{number}" -n 5 --format="%H %s"`), confirm with the user if ambiguous, and cherry-pick it.
7. Reply in one line: applied short SHAs, or the conflict state.

## Conflicts
- Edit only the conflicting hunks, and only to add the PR's changed lines. Keep the current branch's other code as is.
- Never replace a whole file with the PR's version (no `git checkout --theirs/--ours <file>`, no copying the file over).
- Resolve only files the PR touched, keeping both sides' intent. Then `git add` only those resolved files (the one allowed staging exception) and `git cherry-pick --continue`.
- Commit that becomes empty: `git cherry-pick --skip` and mention it.
- If a conflict is unclear, stop and ask. Never guess.
- `git cherry-pick --abort` only if the user asks.

## Rules
- Stay on the current branch. Never switch, create, or delete branches.
- Never pick merge commits or base-into-PR merges.
- Don't push, amend, or rebase unless asked.
- Touch only the lines in the PR's diff. Don't reformat, fix, or "improve" other lines in those files.
- After applying, check `git diff $start HEAD --stat` (`$start` from step 5) against the PR's file list; report any extra file or unexpected change.
