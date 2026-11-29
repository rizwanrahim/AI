---
name: bug-summary
description: Writes two detailed messages for a fixed bug, Root cause and Nature of the fix, from the diff. Use when asked to summarize, explain, or document a bug fix, its root cause, or what the fix does.
---

# Bug Summary

## Steps
1. Read the changes and any bug context given: `git diff HEAD` for staged plus unstaged, or `git diff <base>...HEAD` if already committed. `git status --short` shows untracked files, which the diff omits, so read those directly.
2. Get exact line numbers from the diff hunk headers (`@@ -old,len +new,len @@`): old numbers for the faulty code, new numbers for the fix. Use `git blame` if a hunk is ambiguous.
3. If the cause isn't clear from the diff, ask instead of guessing (this replaces the two-section output).
4. Write the two sections (see **Step 4**).

## Step 4: Write the sections
4.1. Root cause: what was wrong, where (file, function, or component), why it happened, and the condition that triggered the bug. Reference the faulty code with pre-change line numbers.

4.2. Nature of the fix: what changed and where, how it removes the root cause, and any behavior or side effect to be aware of. Reference the changed code with post-change line numbers.

## Rules
- Each section is one detailed paragraph, no bullets or code fences.
- Reference code as `FileName.ext:line` in backticks (e.g. `spread.ts:42`; use a range like `spread.ts:42-50` for multiple lines).
- Be specific (real files, functions, values from the diff) and describe the cause, not the symptom; never "fixed the issue".
- Plain wording a reviewer can paste into a PR or work item. No tests, ticket numbers, or commit-style prefixes unless asked.

## Output
Exactly these two sections and nothing else (the only exception is the question in step 3):

**Root cause**
<paragraph>

**Nature of the fix**
<paragraph>
