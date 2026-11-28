---
name: apply-pr
description: Applies (cherry-picks or backports) only a PR's own commits into the current branch. Use when the user gives a PR number or URL and wants its changes copied, ported, or backported here.
---

# Apply PR

Apply only the PR's own commits to the current branch. Skip merge commits and unrelated history.

## Steps
1. Get the PR number from the message or URL. Get its target branch `{base}` from the user (or `gh pr view {number} --json baseRefName -q .baseRefName` if `gh` is available); ask if still unknown.
2. Run `git status --porcelain`. If not empty, stop and ask the user to commit or stash.
3. Fetch: `git fetch origin {base} pull/{number}/head`
4. List the PR's commits, oldest first: `git log --no-merges --reverse --format=%H origin/{base}..FETCH_HEAD`
5. Apply them: `git cherry-pick -x {sha1} {sha2} ...` (`-x` records the source commit).
6. No commits listed in step 4 (squash or rebase merge): find the merged commit on `origin/{base}` (`git log origin/{base} --grep "#{number}" -n 5 --format="%H %s"`), confirm with the user if ambiguous, and cherry-pick it.
7. Reply in one line: applied short SHAs, or the conflict state.

## Conflicts
- Edit only the conflicting hunks, and only to add the PR's changed lines. Keep the current branch's other code as is.
- Never replace a whole file with the PR's version (no `git checkout --theirs/--ours <file>`, no copying the file over).
- Resolve only files the PR touched, keeping both sides' intent. Then `git add` those files and `git cherry-pick --continue`.
- Commit that becomes empty: `git cherry-pick --skip` and mention it.
- If a conflict is unclear, stop and ask. Never guess.
- `git cherry-pick --abort` only if the user asks.

## Rules
- Stay on the current branch. Never switch, create, or delete branches.
- Never pick merge commits or base-into-PR merges.
- Don't push, amend, or rebase unless asked.
- Touch only the lines in the PR's diff. Don't reformat, fix, or "improve" other lines in those files.
- After applying, check `git diff HEAD~{n} --stat` (n = commits applied) against the PR's file list; report any extra file or unexpected change.
