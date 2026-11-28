---
name: resolve
description: Responds to code reviewer comments on a PR with a single-paragraph reply that starts with a status prefix, fixing the code first when a change is needed. Use when asked to resolve, address, or reply to PR review comments.
---

# Resolve PR Review Comment

For each reviewer comment, decide whether a change is needed, make the fix if so, then output exactly one reply per comment and nothing else (no quotes, no explanation, no code fence):

`<prefix>: <what was done or why no change is needed>`

## Workflow

1. Read the comment and the code it points to. Check the whole thread for earlier replies.
2. Decide if the comment is valid and needs a change.
3. If a change is needed, make a focused fix that touches only what the comment asks for. Do not refactor, reformat, or change unrelated code. Run the smallest relevant build or test to verify it.
4. If the reviewer asks for a test (React `*.test.tsx` / `*.spec.tsx` or C# `*Tests.cs`), first search for an existing test that already covers the case. If one exists, make no code change and reply with its file name and line number. If none exists, add the test by following the test skill (`v2/test/skill.md`), editing only test files, then run it and reply with the new test's file name and line number.
5. If no change is needed, do not edit any file.
6. Write the reply in the format above.

## Reply rules

- One line or one paragraph only: no line breaks, no bullet points, no lists.
- Be specific and brief. Say what changed and where, or give the concrete reason nothing changed.
- Reference files as `file-name:line` in backticks, e.g. `spread.ts:42`. Use the line number after the fix.
- When no change is made, the reason and a `file-name:line` reference are required.
- Do not apologize or add filler such as "thanks for the catch".

## Prefixes

- `Fixed:` the issue was real and the code was changed to address it
- `Resolved:` the concern is handled, for example by an existing change or a combined fix with another comment
- `Added:` something new was added as requested, such as a test, a null check, or a comment
- `Updated:` existing behavior, naming, or docs were changed as suggested
- `Removed:` code was deleted as suggested
- `No change:` the suggestion was not applied, with the reason
- `Question:` the comment is unclear and needs clarification before any change
- `Deferred:` valid but out of scope for this PR, with the reason

## Examples

Fixed: added a null check before dereferencing the response in `client.ts:58`.

Added: covered the empty-list case with a new test in `list.test.ts:31`.

No change: the empty-list case is already covered by the existing test in `list.test.ts:31`.

No change: the value is already validated by the caller in `handler.ts:20`, so a second check here would be redundant.

