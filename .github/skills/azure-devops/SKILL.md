---
name: azure-devops
description: Fetches an Azure DevOps story or bug (id, title, description, acceptance criteria or repro steps) and saves it to a Markdown file the user provides. Use when the user gives a work item ID or URL and asks to fetch, export, or save it.
---

# Azure DevOps Work Item

Follow the **Azure DevOps auth** rules in `../shared/conventions.md` (PAT scope: Work Items - Read).

## Inputs
- Work item ID or URL `https://dev.azure.com/{org}/{project}/_workitems/edit/{id}`.
- `org`/`project`: taken from the URL; if empty, the script fills them from the repo's Azure DevOps git remote (`dev.azure.com`, `ssh.dev.azure.com`, or `*.visualstudio.com`). Ask the user only if the script reports none found.
- Output `.md` path. Ask if missing; never choose one yourself.

## Steps
1. Run the script next to this file:
   ```powershell
   .\get-azure-workitem.ps1 -Id <id> -OutFile <path-to-md>
   .\get-azure-workitem.ps1 -Url <work-item-url> -OutFile <path-to-md>
   ```
   Add `-Org <org> -Project <project>` (with `-Id`) only to override the git remote values.
2. Reply with the script's one-line output (`Saved! [<id>] <title> -> <file path>`) and stop.

## Script behavior (do not reimplement)
- Appends new items; replaces the section if the Id already exists.
- Bug -> Repro Steps; every other type (Story, Task, Feature, Epic) -> Acceptance Criteria. Empty fields -> `_None provided._`. HTML is stripped.
- Also saved: Type, Id, State, Area, Iteration, and Tags.

## Example output
```markdown
## [12399] Login page throws 500 on empty username

- **Type:** Bug
- **Id:** 12399
- **State:** Active
- **Area:** Web\Auth
- **Iteration:** Sprint 12
- **Tags:** login

### Description
Submitting the login form with an empty username returns an HTTP 500 error.

### Repro Steps
1. Open /login
2. Leave username blank and click Sign in
3. Observe the 500 error instead of a validation message

---
```
