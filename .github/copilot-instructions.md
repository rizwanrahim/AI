# Copilot Instructions

## Steps
1. Read the matching skill in `./skills/<name>/SKILL.md` first. Shared rules: `./skills/conventions.md`. Scripts are PowerShell (5.1 or 7).
2. For every new story, bug, feature, or change request, plan first per `plan-it`. Skip for questions, trivial edits (one file, no logic change), and tasks handled by another skill.
3. Before changing code, follow nearby examples for structure, naming, formatting, and patterns (React, ASP.NET Web API, SQL/DACPAC). Don't invent conventions; call out conflicts.
4. Implement, keeping changes minimal and scoped to the request. Don't run, add, modify, or delete tests (builds are fine) unless a skill (`unit-test`, `resolve-comment`) applies.
5. After the user confirms the change works, offer `unit-test`.
6. After a confirmed bug fix, ask (ask_user) whether to run `bug-summary`; generate only if yes.

## Rules
- Never stage, commit, or push unless asked (exception: `git add` on resolved files in an `apply-pr` conflict). Suggest commit messages as text only.
- Use plain file moves/deletes.
- Azure DevOps uses only env var `AZDO_PAT`; never print or store it (see `azure-devops` skill).

## Output
Reply in one line or a few words unless a skill sets another format; explain in detail only when asked.
