---
name: fix-test
description: Fixes failing React (.tsx) or C# unit tests by editing only the test file, never the source under test. Use when asked to fix, repair, or make a failing test pass.
---

# Fix Test

Fix failing tests in React (`*.test.tsx` / `*.spec.tsx`) or C# (`*Tests.cs`) projects.

## Rules
- Edit ONLY the test file (`.test.tsx`/`.spec.tsx` or the C# test file). Never modify the original/source file.
- If the failure is a genuine bug in the source, do not change it; report it instead.
- Do not delete tests or weaken assertions just to get a pass; update stale expectations, mocks, selectors, or setup.

## Steps
1. Identify the stack: `package.json` (React) or `*.csproj`/`*.sln` (C#).
2. Run the focused (failing) test first:
   - React: `npx jest <file> -t "<test name>"` (or `npx vitest run <file> -t "<name>"`)
   - C#: `dotnet test --filter "FullyQualifiedName~<TestName>"`
3. Read the error, fix the test file only, re-run the focused test until it passes.
4. Run the full suite:
   - React: `npm run testCI`
   - C#: `dotnet test`
5. Confirm all tests pass.

## Output
When done, reply with only `Test Pass!!` and stop. If tests still fail, or the cause is a source bug, reply with only `Test Fail: <short reason>` instead.
