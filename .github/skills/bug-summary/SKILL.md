---
name: bug-summary
description: Writes two detailed messages for a fixed bug, Root cause and Nature of the fix, from the diff. Use when asked to summarize, explain, or document a bug fix, its root cause, or what the fix does.
---

# Bug Summary

Read the changes (`git diff HEAD` for staged plus unstaged, or `git diff <base>...HEAD` if already committed; `git status --short` shows untracked files, which the diff omits, so read those directly) and any bug context given. Get exact line numbers from the diff hunk headers (`@@ -old,len +new,len @@`): old numbers for the faulty code, new numbers for the fix; use `git blame` if a hunk is ambiguous. Output exactly these two sections and nothing else (the only exception is asking a question when the cause is unclear, see Rules):

**Root cause**
<paragraph>

**Nature of the fix**
<paragraph>

## Rules
- Each section is one detailed paragraph, no bullets or code fences.
- Root cause: what was wrong, where (file, function, or component), why it happened, and the condition that triggered the bug.
- Nature of the fix: what changed and where, how it removes the root cause, and any behavior or side effect to be aware of.
- In both sections, reference the code as `FileName.ext:line` in backticks (e.g. `spread.ts:42`; use a range like `spread.ts:42-50` when the code spans multiple lines), using the file name and line number from the diff. Root cause points to the faulty code (pre-change line numbers); Nature of the fix points to the changed code (post-change line numbers).
- Be specific (real files, functions, values from the diff) and describe the cause, not the symptom; never "fixed the issue".
- Plain wording a reviewer can paste into a PR or work item. No tests, ticket numbers, or commit-style prefixes unless asked.
- If the cause isn't clear from the diff, ask instead of guessing (this replaces the two-section output).
