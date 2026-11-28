# Skills

Each skill lives in `<name>/SKILL.md`. Shared rules are in `shared/conventions.md`.

## Setup (Azure DevOps skills)
1. Create a PAT with the scopes listed under **PAT scopes** in `shared/conventions.md`.
2. In PowerShell: `$env:AZDO_PAT = "<pat>"` (never commit or paste it anywhere).
3. Scripts run on Windows PowerShell 5.1 or PowerShell 7.

## Scripts
- `azure-devops/get-azure-workitem.ps1`: saves a work item to a Markdown file.
- `resolve-comment/get-pr-comments.ps1`: lists active/pending PR comment threads.
- `shared/azure-devops.psm1`: shared auth, retry, and paging helpers.
