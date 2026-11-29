---
name: apply-pr
description: Applies (cherry-picks or backports) only an Azure DevOps PR's own commits into the current branch. Use when the user gives a PR number or URL and wants its changes copied, ported, or backported here.
---

# Apply PR

Apply only the PR's own commits to the current branch. Skip merge commits and unrelated history.

## Steps
1. Get the PR number from the message or URL (`https://dev.azure.com/{org}/{project}/_git/{repo}/pullrequest/{id}`). Get its target branch `{base}` and source branch `{source}` from the user; ask if unknown.
2. Run `git status --porcelain`. If not empty, stop and ask the user to commit or stash.
3. Fetch: `git fetch origin {base} {source}`. The PR tip is `FETCH_HEAD`.
4. List the PR's commits, oldest first, from the merge base. If shallow (`git rev-parse --is-shallow-repository` prints `true`), run `git fetch --unshallow` first. PowerShell:
   `$mb = git merge-base origin/{base} FETCH_HEAD` then `git log --no-merges --reverse --format=%H "$mb..FETCH_HEAD"`
5. Run `$start = git rev-parse HEAD`, then `git cherry-pick -x {sha1} {sha2} ...`. An already-applied or empty commit: `git cherry-pick --skip` and mention it. On conflicts, see **Conflicts**.
6. Edge case, no commits in step 4 (squash/rebase merge): find the merged commit (`git log origin/{base} --grep "PR {number}" -n 5 --format="%H %s"`; titled `Merged PR {number}: ...`), confirm with the user if ambiguous, and cherry-pick it.
7. Check `git diff $start HEAD --stat` against the PR's file list; report any extra file.
8. Reply per **Output**.

## Conflicts
5.1. Edit only conflicting hunks, only to add the PR's changed lines; keep the branch's other code. Never take a whole file from either side (no `--theirs/--ours`, no file copy).

5.2. Resolve only files the PR touched, keeping both sides' intent. `git add` only those files (the one allowed staging exception), then `git cherry-pick --continue`.

5.3. If unclear, stop and ask. `git cherry-pick --abort` only if asked.

## Rules
- Stay on the current branch; never switch, create, or delete branches.
- Never pick merge commits. Don't push, amend, or rebase unless asked.
- Don't reformat or "improve" lines outside the PR's diff.

## Output
One line: the applied short SHAs, or the conflict state.
