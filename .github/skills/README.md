# Skills

Each skill lives in `<name>/SKILL.md`. Shared rules are in `shared/conventions.md`.

| Skill | Trigger | Input | Output |
|---|---|---|---|
| `plan-it` | Plan or scope a story, bug, feature, or change | Chat or Markdown | Implementation plan |
| `unit-test` | Add, cover, repair, or fix React/C# tests | Test request or diff | Test result |
| `azure-devops` | Fetch/save a work item, or list active PR comments | Work-item ID/URL and output path, or PR URL | Markdown work-item entry, or comment list |
| `resolve-comment` | Address PR comments | Pasted comments or screenshot, optional story context | Paste-ready replies |
| `apply-pr` | Cherry-pick or backport a PR | PR URL/number and base branch | Applied commits or conflict state |
| `git-message` | Generate a commit message | Git diff | One commit-message line |
| `bug-summary` | Summarize a completed bug fix | Diff and bug context | Root cause and nature of fix |
| `project-conventions` | Set up or update project coding conventions | Project files | Approved project-specific instructions |

## Shared rules
- Azure DevOps authentication and API helpers: `azure-devops/SKILL.md`, `azure-devops/azure-devops.psm1`
- Test files and commands: `shared/conventions.md`
- File and work-item references: `shared/conventions.md`

## Setup (Azure DevOps skills)
1. Create a PAT with the scopes listed under **PAT scopes** in `azure-devops/SKILL.md`.
2. In PowerShell: `$env:AZDO_PAT = "<pat>"` (never commit or paste it anywhere).
3. Scripts run on Windows PowerShell 5.1 or PowerShell 7.

## Scripts
- `azure-devops/get-azure-workitem.ps1`: saves a work item to a Markdown file.
- `azure-devops/get-pr-comments.ps1`: lists active/pending PR comment threads.
- `azure-devops/azure-devops.psm1`: shared auth, retry, and paging helpers.
