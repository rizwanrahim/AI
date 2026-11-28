---
name: azure-devops
description: Pulls an Azure DevOps story or bug (Id, title, description, acceptance criteria or repro steps) using PowerShell and a PAT, and stores it in a Markdown file the user provides. Use when the user gives a work item ID or URL and asks to fetch, export, or save it.
---

# Azure DevOps Work Item

## Inputs

- Work item ID or URL (`https://dev.azure.com/{org}/{project}/_workitems/edit/{id}`). From a URL, take `org`, `project`, `id`.
- Output `.md` file path (ask if not provided). Never choose a path yourself.
- PAT in env var `AZDO_PAT` (scope: Work Items â€“ Read). If unset, ask the user to run `$env:AZDO_PAT = "<pat>"`. Never ask for the PAT in chat or write it to any file.
- If `org`/`project` are not in the URL, ask the user.

## Steps

1. Run the script (it lives next to this file):

```powershell
.\get-azure-workitem.ps1 -Org <org> -Project <project> -Id <id> -OutFile <path-to-md>
```
2. Reply with exactly one line and stop: `Saved! [<id>] <title> -> <file path>`. No other explanation.

## Rules

- Append new items; replace the existing section if the same Id is already in the file.
- Empty fields become `_None provided._`. No raw HTML in the output.
- Bug â†’ Repro Steps; Story/other â†’ Acceptance Criteria.
- On 401/203 tell the user the PAT is invalid, expired, or lacks scope. On 404 check the org, project, and Id.
- The colon before the PAT in Basic auth is required.

## Example output

```markdown
## [12345] User can reset password via email

- **Type:** User Story
- **Id:** 12345

### Description
As a registered user, I want to reset my password through an emailed link so that I can regain access to my account.

### Acceptance Criteria
- Reset link is emailed within 1 minute of the request
- Link expires after 24 hours
- Password must meet complexity rules

---

## [12399] Login page throws 500 on empty username

- **Type:** Bug
- **Id:** 12399

### Description
Submitting the login form with an empty username returns an HTTP 500 error.

### Repro Steps
1. Open /login
2. Leave username blank and enter any password
3. Click Sign in
4. Observe the 500 error instead of a validation message

---
```


