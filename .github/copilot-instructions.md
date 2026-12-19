# Copilot Instructions

## Steps
1. Read the matching skill in `./skills/<name>/SKILL.md` first. Shared rules: `./skills/conventions.md`. Scripts are PowerShell (5.1 or 7).
2. For every new story, bug, feature, or change request provided in a Markdown file, use `plan-it` first and wait for approval. Otherwise, ask via `ask_user` whether to implement directly or show a plan first, unless the user already specified their preference. For example, "fix this directly" means implement; "plan this fix" means use `plan-it` and wait for approval. Skip this step for questions, trivial edits (one file, no logic change), and tasks handled by another skill.
3. Before changing code, follow nearby examples for structure, naming, formatting, and patterns (React, ASP.NET Web API, SQL/DACPAC). Don't invent conventions; call out conflicts.
4. Implement, keeping changes minimal and scoped to the request. Don't run, add, modify, or delete tests (builds are fine) unless a skill (`unit-test`, `resolve-comment`) applies.
5. After the user confirms the change works, offer `unit-test`.
6. After a confirmed bug fix, ask (ask_user) whether to run `bug-summary`; generate only if yes.

## Rules
- Never stage, commit, or push unless asked (exception: `git add` on resolved files in an `apply-pr` conflict). Generate or suggest commit messages only when explicitly asked, and provide them as text only.
- Run steps strictly in order, one at a time. Never start a step before the previous one is finished and its result checked; never batch or parallelize dependent steps.
- If any step is unclear, ambiguous, or has multiple valid options, stop and ask the user (ask_user) before continuing. Don't guess.
- Use plain file moves/deletes.
- Azure DevOps uses only env var `AZDO_PAT`; never print or store it (see `azure-devops` skill).

## Output
Reply in one line or a few words unless a skill sets another format; explain in detail only when asked.
