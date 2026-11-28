# Copilot Instructions

## Skills
Read the matching skill before starting a task. Paths are relative to this file.

| Skill | Use when | Path |
|---|---|---|
| azure-devops | User gives a work item ID/URL to fetch or save | `./skills/azure-devops/SKILL.md` |
| unit-test | User asks to add, write, cover, or fix unit tests | `./skills/unit-test/SKILL.md` |
| resolve-comment | User asks to resolve or reply to PR review comments | `./skills/resolve-comment/SKILL.md` |
| plan-it | User asks to plan, scope, or break down a story, bug, or change | `./skills/plan-it/SKILL.md` |
| git-message | User asks for a commit message | `./skills/git-message/SKILL.md` |
| bug-summary | User asks to explain or document a bug fix (Root cause, Nature of the fix) | `./skills/bug-summary/SKILL.md` |
| apply-pr | User gives a PR number/URL to cherry-pick or backport | `./skills/apply-pr/SKILL.md` |

Shared rules used by several skills live in `./skills/shared/conventions.md`; shared script code lives in `./skills/shared/azure-devops.psm1`.

## Rules
- Start every new task (story, bug, feature, or change request) with a plan, before touching code. Follow `./skills/plan-it/SKILL.md`. Skip the plan for simple questions, trivial one-line edits, and any task handled by a skill other than `plan-it`.
  - User gave a `.md` file: append the plan to that file and reply only `check the plan <filename.md>`.
  - Otherwise: show the plan in chat and wait for approval, then implement it.
- Do NOT run, add, modify, or delete tests while implementing (a build is fine). When the user invokes a skill, that skill's own rules override this one (e.g. `resolve-comment` and `unit-test` may handle tests). Once the user confirms the change works (or you ask them), offer to write or run tests via the `unit-test` skill.
- Once a bug fix is confirmed working, ask the user (use ask_user) whether to generate the Root cause and Nature of the fix messages via the `bug-summary` skill. Generate only if they say yes.
- Do NOT stage by any means (`git add`, `git mv`, `git rm`, etc.), and do NOT run `git commit` or `git push`, unless the user asks (only exception: `git add` on resolved files during an `apply-pr` conflict). Use plain file moves/deletes instead. Only suggest commit messages as text.
- Keep changes minimal and scoped to the request.
- Reply in one line or a few words, unless the skill specifies another output format. Explain in detail only when asked.
- Azure DevOps access always uses the PAT in env var `AZDO_PAT`. Never print, echo, log, or write it anywhere (see `./skills/shared/conventions.md`).
