# Copilot Instructions

## Skills
Read the matching skill before starting a task. Paths are relative to this file.

| Skill | Purpose | Path |
|---|---|---|
| azure-devops | Fetch and save a work item | `./azure-devops/SKILL.md` |
| unit-test | Write or fix unit tests | `./unit-test/SKILL.md` |
| resolve | Reply to PR review comments | `./resolve/SKILL.md` |
| git-message | Write a commit message | `./git-message/SKILL.md` |

Shared rules used by several skills live in `./shared/conventions.md`; shared script code lives in `./shared/azure-devops.psm1`.

## Rules
- Do NOT run, add, modify, or delete tests unless the user asks or a skill above requires it.
- Do NOT run `git commit` or `git push` unless the user asks. Only suggest commit messages as text.
- Keep changes minimal and scoped to the request.
- Reply in one line or a few words. Explain in detail only when asked.
