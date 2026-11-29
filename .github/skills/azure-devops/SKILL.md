---
name: azure-devops
description: Fetches Azure DevOps data. Saves a story or bug (title, description, acceptance criteria or repro steps) to a Markdown file, or lists active comment threads of a pull request. Use when the user gives a work item ID/URL or a PR URL and asks to fetch, export, save, list, or show it.
---

# Azure DevOps

Scripts live next to this file and import `azure-devops.psm1`. Follow **File references** in `../conventions.md`.

| Request | Go to |
|---|---|
| Work item ID or `_workitems/edit/{id}` URL: fetch/save it | `workitem.md` |
| PR URL `.../pullrequest/{id}`: list/show review comments | **PR comments** below |

## Auth
- PAT comes only from env var `AZDO_PAT`. If unset, ask the user to run `$env:AZDO_PAT = "<pat>"`.
- Never ask for, print, echo, log, or write the PAT (URLs, errors, files). To check it is set: `if ($env:AZDO_PAT) { ... }`.
- Scopes: work item = Work Items - Read; PR comments = Code - Read.

## PR comments
Input: `https://dev.azure.com/{org}/{project}/_git/{repo}/pullrequest/{id}`.
1. Run `.\get-pr-comments.ps1 -Url <pr-url>`.
2. Show its output as is, one line per comment: `<user>: <filename> - <comment>`.
3. End with: `Found <n> active comments. Say "resolve them" to start.` Then stop; do not read code or edit (resolving is the `resolve-comment` skill).
