---
name: azure-devops
description: Fetches an Azure DevOps story or bug (id, title, description, acceptance criteria or repro steps) and saves it to a Markdown file the user provides. Use when the user gives a work item ID or URL and asks to fetch, export, or save it.
---

# Azure DevOps Work Item

Always authenticate with the PAT in env var `AZDO_PAT`; never print or leak it. Follow the **Azure DevOps auth** rules in `../shared/conventions.md` (PAT scope: Work Items - Read).

## Inputs
- Work item ID or URL `https://dev.azure.com/{org}/{project}/_workitems/edit/{id}`. Ask for `org`/`project` if not in the URL.
- Output `.md` path. Ask if missing; never choose one yourself.

## Steps
1. Run the script next to this file:
   ```powershell
   .\get-azure-workitem.ps1 -Org <org> -Project <project> -Id <id> -OutFile <path-to-md>
   ```
   or with a URL: `.\get-azure-workitem.ps1 -Url <work-item-url> -OutFile <path-to-md>`
2. Reply with the script's one-line output (`Saved! [<id>] <title> -> <file path>`) and stop.

## Script behavior (do not reimplement)
- Appends new items; replaces the section if the Id already exists.
- Bug -> Repro Steps; Story/other -> Acceptance Criteria. Empty fields -> `_None provided._`. HTML is stripped.

## Example output
```markdown
## [12399] Login page throws 500 on empty username

- **Type:** Bug
- **Id:** 12399

### Description
Submitting the login form with an empty username returns an HTTP 500 error.

### Repro Steps
1. Open /login
2. Leave username blank and click Sign in
3. Observe the 500 error instead of a validation message

---
```
