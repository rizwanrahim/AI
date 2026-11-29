# Copilot Instructions

## Skills
Skills live in `./skills/<name>/SKILL.md`; read the matching one first. Shared rules: `./skills/conventions.md`. Scripts are PowerShell (5.1 or 7).

## Rules
- Before changing code, follow nearby examples for structure, naming, formatting, and patterns (React, ASP.NET Web API, SQL/DACPAC). Don't invent conventions; call out conflicts.
- Plan first for every new story, bug, feature, or change request, per `plan-it`. Skip for questions, trivial edits (one file, no logic change), and tasks handled by another skill.
- No running, adding, modifying, or deleting tests while implementing (builds are fine), unless a skill (`unit-test`, `resolve-comment`) applies. After the user confirms the change works, offer `unit-test`.
- After a confirmed bug fix, ask (ask_user) whether to run `bug-summary`; generate only if yes.
- Never stage, commit, or push unless asked (exception: `git add` on resolved files in an `apply-pr` conflict). Use plain file moves/deletes. Suggest commit messages as text only.
- Keep changes minimal and scoped to the request.
- Reply in one line or a few words unless a skill sets another format; explain in detail only when asked.
- Azure DevOps uses only env var `AZDO_PAT`; never print or store it (see `azure-devops` skill).
