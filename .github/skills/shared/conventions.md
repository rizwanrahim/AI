# Shared Conventions

Rules referenced by more than one skill. Change them here only.

## Azure DevOps auth
- PAT comes from env var `AZDO_PAT`. If unset, ask the user to run `$env:AZDO_PAT = "<pat>"`.
- Always use the PAT from `AZDO_PAT` for every Azure DevOps request; never accept or hardcode one elsewhere.
- Never ask for the PAT in chat, print/echo it (e.g. `echo $env:AZDO_PAT`), log it, include it in command output, URLs, or error text, or write it to any file. To check it is set, test without printing: `if ($env:AZDO_PAT) { ... }`.
- Scripts use `shared/azure-devops.psm1`; it maps 401/203 to "PAT invalid, expired, or lacks scope", 403 to "access denied: PAT lacks the required scope", and 404 to "check org/project/id".

### PAT scopes
| Skill | Scope |
|---|---|
| fetch-azure-workitem | Work Items - Read |
| fetch-azure-devops-pr | Code - Read |

## Test files
- React: `*.test.tsx`, `*.test.ts`, `*.spec.tsx`. C#: `*Tests.cs` in test projects.
- Edit only test files. Never edit source, configs, migrations, or SQL.
- If a failure is a real source bug, report it; do not fix the source.
- Never delete, skip, or loosen assertions to make a test pass.
- Mock APIs and the database; never hit a real SQL Server.

## Test commands
- Check `package.json` scripts first; the commands below are defaults.
- Focused run: `npx jest <file> -t "<name>"` / `dotnet test --filter "FullyQualifiedName~<Name>"`.
- Full run: `npm run testCI` / `dotnet test`.

## File and work-item references
- Code: write as `file-name:line` in backticks, e.g. `spread.ts:42`, using the line number after the edit.
- Work items: write Azure DevOps work items as `!<id>`, e.g. `!12399`.
- Markdown input: reference `.md` files by their workspace-relative path.
- Apply these rules to plans, test reports, PR replies, and bug summaries.
