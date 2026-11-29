---
name: azure-devops
description: Fetches Azure DevOps data. Saves a story or bug (title, description, acceptance criteria or repro steps) to a Markdown file, or lists active comment threads of a pull request. Use when the user gives a work item ID/URL or a PR URL and asks to fetch, export, save, list, or show it.
---

# Azure DevOps

Scripts live next to this file and import `azure-devops.psm1`. Follow **File references** in `../conventions.md`.

## Steps
1. Check the PAT (see **Auth**).
2. Route the request:
   - Work item ID or `_workitems/edit/{id}` URL (fetch/save it): follow `workitem.md`.
   - PR URL `.../pullrequest/{id}` (list/show review comments): follow **PR comments**.
3. Reply per **Output**.

## Auth
- PAT comes only from env var `AZDO_PAT`. If unset, ask the user to run `$env:AZDO_PAT = "<pat>"`.
- Never ask for, print, echo, log, or write the PAT (URLs, errors, files). To check it is set: `if ($env:AZDO_PAT) { ... }`.
- Scopes: work item = Work Items - Read; PR comments = Code - Read.

## PR comments
Input: `https://dev.azure.com/{org}/{project}/_git/{repo}/pullrequest/{id}`.

2.1. Run `.\get-pr-comments.ps1 -Url <pr-url>`.

2.2. Do not read code or edit (resolving is the `resolve-comment` skill).

## Output
- Work item: the script's one line `Saved! [<id>] <title> -> <file path>`, then stop.
- PR comments: the script's output as is, one line per comment (`<user>: <filename> - <comment>`), ending with its own `Found <n> active comments...` line, then stop.
