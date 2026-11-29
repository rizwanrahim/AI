---
name: unit-test
description: Writes, updates, or fixes React (.tsx/.ts) or C# unit tests, editing only test files and never the source under test. Use when asked to add, write, cover, fix, repair, or make a failing test pass.
---

# Unit Test

Follow the **Test files** and **Test commands** rules in `../conventions.md`. Invoking this skill overrides the global "no tests while implementing" rule.

## Steps
1. Identify the stack: `package.json` (React) or `*.csproj`/`*.sln` (C#). If both exist, pick the stack of the target file; ask if still unclear.
2. Write mode, if the user asked to add or cover behavior (see **Step 2: Write**).
3. Fix mode, if a test is failing (see **Step 3: Fix**).
4. Reply per **Output**.

## Step 2: Write
2.1. Find the target: the user's request, else `git diff` and `git diff --staged`. If nothing changed and nothing was named, ask what to test.

2.2. Search for an existing test covering the case. If found, stop and report its `file-name:line`.

2.3. Add to the nearest existing test file, matching its style, mocks, and helpers. Create a new file only if none exists.

2.4. Cover happy path, edge cases, and errors for the target behavior only.

2.5. Run the focused test. Run the full suite only if you changed shared helpers or mocks, or the user asks. Fix failures in test code only. If the full suite has unrelated failures, stop and report them; do not fix them.

## Step 3: Fix
3.1. Run the failing test focused and read the error.

3.2. If the cause is a source bug, stop and report `Source Bug: <file-name:line>`. Otherwise fix stale expectations, mocks, selectors, or setup in the test file. Re-run until it passes.

3.3. Run the full suite and confirm all tests pass.

## Output
Reply with only one line:
- Write: `Test Added: <file-name:line>`, `Test Exists: <file-name:line>`, or `Test Fail: <short reason>`
- Fix: `Test Pass`, `Test Fail: <short reason>`, or `Source Bug: <file-name:line>` when the cause is in the source
