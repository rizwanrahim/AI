# Azure DevOps Work Item

Follow the **Auth** rules in `SKILL.md`.

## Inputs
- Work item ID or URL `https://dev.azure.com/{org}/{project}/_workitems/edit/{id}`.
- `org`/`project`: taken from the URL; if empty, the script fills them from the repo's Azure DevOps git remote (`dev.azure.com`, or `ssh.dev.azure.com`). Ask the user only if the script reports none found.
- Output `.md` path. Ask if missing; never choose one yourself.

## Steps
1. Run the script next to this file:
   ```powershell
   .\get-azure-workitem.ps1 -Id <id> -OutFile <path-to-md>
   .\get-azure-workitem.ps1 -Url <work-item-url> -OutFile <path-to-md>
   ```
   Add `-Org <org> -Project <project>` (with `-Id`) only to override the git remote values.
2. Reply per **Output** and stop.

## Script behavior (do not reimplement)
- Appends new items; replaces the section if the Id already exists.
- Bug -> Repro Steps; other types -> Acceptance Criteria. Empty -> `_None provided._`. HTML stripped. Only Id, Title, Description, and Acceptance Criteria/Repro Steps are saved.
- Output format: `## [<id>] <title>`, then `### Description`, then `### Repro Steps` or `### Acceptance Criteria`, then `---`.

## Output
The script's one-line output: `Saved! [<id>] <title> -> <file path>`.
