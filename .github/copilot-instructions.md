# Copilot Instructions

## Skills
Read the matching skill before starting a task. Each skill lives in `./skills/<name>/SKILL.md` (paths relative to this file); its front-matter `description` says when to use it. Available: `fetch-azure-workitem`, `unit-test`, `fetch-azure-devops-pr`, `resolve-comment`, `plan-it`, `git-message`, `bug-summary`, `apply-pr`, `project-conventions`.

Shared rules live in `./skills/shared/conventions.md`; shared script code lives in `./skills/shared/azure-devops.psm1`. Scripts are PowerShell (Windows PowerShell 5.1 or 7).

## Rules
- Before changing code, inspect nearby examples and follow the project's existing structure, naming, formatting, and patterns for the relevant React, ASP.NET Web API, and SQL/DACPAC components. Do not invent conventions; call out conflicts or necessary deviations.
- Start every new task (story, bug, feature, or change request) with a plan, before touching code. Follow `./skills/plan-it/SKILL.md`. Skip the plan for simple questions, trivial edits (one file, no logic change, e.g. typo, rename, comment), and any task handled by a skill other than `plan-it`.
  - User gave a `.md` file: append the plan to that file and reply only `check the plan <filename.md>`.
  - Otherwise: show the plan in chat and wait for approval, then implement it.
- While implementing, builds are allowed; do NOT run, add, modify, or delete tests. When the user invokes a skill, that skill's own rules override this one (e.g. `resolve-comment` and `unit-test` may handle tests). Once the user confirms the change works (or you ask them), offer to write or run tests via the `unit-test` skill.
- Once a bug fix is confirmed working, ask the user (use ask_user) whether to generate the Root cause and Nature of the fix messages via the `bug-summary` skill. Generate only if they say yes.
- Do NOT stage by any means (`git add`, `git mv`, `git rm`, etc.), and do NOT run `git commit` or `git push`, unless the user asks (only exception: `git add` on resolved files during an `apply-pr` conflict). Use plain file moves/deletes instead. Only suggest commit messages as text.
- Keep changes minimal and scoped to the request.
- Reply in one line or a few words, unless a skill specifies another output format (e.g. `bug-summary` two sections, `plan-it` plan shown in chat, `resolve-comment` reply text). Explain in detail only when asked.
- Azure DevOps access always uses the PAT in env var `AZDO_PAT`. Never print, echo, log, or write it anywhere (see `./skills/shared/conventions.md`).
