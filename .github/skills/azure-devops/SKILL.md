---
name: azure-devops
description: Fetches Azure DevOps data. Saves a story or bug (title, description, acceptance criteria or repro steps) to a Markdown file, or lists active comment threads of a pull request. Use when the user gives a work item ID/URL or a PR URL and asks to fetch, export, save, list, or show it.
---

# Azure DevOps

Read only the file that matches the request:

| Request | Read |
|---|---|
| Work item ID or `_workitems/edit/{id}` URL: fetch/save it | `workitem.md` |
| PR URL `.../pullrequest/{id}`: list/show review comments | `pr-comments.md` |

Scripts live next to this file and import `azure-devops.psm1` (shared auth, retry, and paging helpers).

## Auth
- PAT comes from env var `AZDO_PAT`. If unset, ask the user to run `$env:AZDO_PAT = "<pat>"`.
- Always use the PAT from `AZDO_PAT` for every Azure DevOps request; never accept or hardcode one elsewhere.
- Never ask for the PAT in chat, print/echo it (e.g. `echo $env:AZDO_PAT`), log it, include it in command output, URLs, or error text, or write it to any file. To check it is set, test without printing: `if ($env:AZDO_PAT) { ... }`.
- The module maps 401/203 to "PAT invalid, expired, or lacks scope", 403 to "access denied: PAT lacks the required scope", and 404 to "check org/project/id".

### PAT scopes
| Task | Scope |
|---|---|
| Work item | Work Items - Read |
| PR comments | Code - Read |
