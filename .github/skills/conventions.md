# Shared Conventions

Rules referenced by more than one skill. Change them here only.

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
- Code: write as `file-name:line` in backticks, e.g. `spread.ts:42`; use a range like `spread.ts:42-50` when the code spans multiple lines, using the line number after the edit.
- Work items: write Azure DevOps work items as `!<id>`, e.g. `!12399`.
- Markdown input: reference `.md` files by their workspace-relative path.
- Apply these rules to plans, test reports, PR replies, and bug summaries.
