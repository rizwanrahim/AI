# Copilot Instructions

## Skills
Read the matching skill before starting a task. Paths are relative to this file.

| Skill | Purpose | Path |
|---|---|---|
| azure-devops | Fetch and save a work item | `./skills/azure-devops/SKILL.md` |
| unit-test | Write or fix unit tests | `./skills/unit-test/SKILL.md` |
| resolve-comment | Reply to PR review comments | `./skills/resolve-comment/SKILL.md` |
| plan-it | Plan a story, bug, or change with Before/After code | `./skills/plan-it/SKILL.md` |
| git-message | Write a commit message | `./skills/git-message/SKILL.md` |
| bug-summary | Write Root cause and Nature of the fix messages for a fixed bug | `./skills/bug-summary/SKILL.md` |
| apply-pr | Apply (cherry-pick) a PR's changes | `./skills/apply-pr/SKILL.md` |

Shared rules used by several skills live in `./skills/shared/conventions.md`; shared script code lives in `./skills/shared/azure-devops.psm1`.

## Rules
- Start every new task (story, bug, feature, or change request) with a plan, before touching code. Follow `./skills/plan-it/SKILL.md`. Skip the plan for simple questions, trivial one-line edits, and the `resolve-comment`, `unit-test`, `git-message`, `bug-summary`, and `apply-pr` skills.
  - User gave a `.md` file: append the plan to that file and reply only `check the plan <filename.md>`.
  - Otherwise: show the plan in chat and wait for approval, then implement it.
- Do NOT run, add, modify, or delete tests while implementing (a build is fine; the `resolve-comment` and `unit-test` skills may handle tests when asked). Once the user confirms the change works (or you ask them), offer to write or run tests via the `unit-test` skill.
- Once a bug fix is confirmed working, ask the user (use ask_user) whether to generate the Root cause and Nature of the fix messages via the `bug-summary` skill. Generate only if they say yes.
- Do NOT stage by any means (`git add`, `git mv`, `git rm`, etc.), and do NOT run `git commit` or `git push`, unless the user asks. Use plain file moves/deletes instead. Only suggest commit messages as text.
- Keep changes minimal and scoped to the request.
- Reply in one line or a few words. Explain in detail only when asked.
