---
name: unit-test
description: Writes, updates, or fixes React (.tsx/.ts) or C# unit tests, editing only test files and never the source under test. Use when asked to add, write, cover, fix, repair, or make a failing test pass.
---

# Unit Test

Follow the **Test files** rules in `../shared/conventions.md`.

## Steps
1. Identify the stack: `package.json` (React) or `*.csproj`/`*.sln` (C#).
2. Pick the mode:
   - **Write**: the user asked to add or cover behavior. Go to Write steps.
   - **Fix**: a test is failing. Go to Fix steps.

### Write steps
1. Find the target: the user's request, else `git diff` and `git diff --staged`. If nothing changed and nothing was named, ask what to test.
2. Search for an existing test covering the case. If found, stop and report its `file-name:line`.
3. Add to the nearest existing test file, matching its style, mocks, and helpers. Create a new file only if none exists.
4. Cover happy path, edge cases, and errors for the target behavior only.
5. Run the focused test, then the full suite. Fix failures in test code only. If the full suite has unrelated failures, stop and report them; do not fix them.

### Fix steps
1. Run the failing test focused and read the error.
2. If the cause is a source bug, stop and report `Test Fail: source bug in <file-name:line>`. Otherwise fix stale expectations, mocks, selectors, or setup in the test file. Re-run until it passes.
3. Run the full suite and confirm all tests pass.

## Output
Reply with only one line:
- Write: `Test Added: <file-name:line>`, `Test Exists: <file-name:line>`, or `Test Fail: <short reason>`
- Fix: `Test Pass` or `Test Fail: <short reason>` (including when the cause is a source bug)
