---
name: resolve-comment
description: Replies to PR review comments with a short status-prefixed reply, fixing code first if needed. Use when asked to resolve, address, or reply to PR review comments.
---

# Resolve PR Review Comment

Uses `../conventions.md` (**File references**).

## Input
The review comment(s) already in chat (pasted text or a screenshot).
Optional story context: a work-item `.md` file or acceptance criteria in chat. If none is supplied, skip story handling in step 1.

## Steps
Repeat for each comment.
1. If story context was supplied, read it before judging. Cite requirements as `!<id>`; if a comment contradicts one, say which, or ask. Never invent acceptance criteria or a work-item reference.
2. Read the full thread and the code it points to, including callers and middleware.
3. Decide if the comment is valid (see **Step 3**).
4. If a change is needed, make a focused fix touching only what was asked and run the smallest relevant build only. Use the `unit-test` skill only if the reviewer asked for a test.
5. If no change is needed, edit nothing.
6. Write the reply (see **Step 6**). Never post it to the PR yourself.

## Step 3: Validity check
Pick the flow that matches the comment's source.

3.1. Human reviewer: change code only for a real bug, security risk, performance issue, broken requirement, or an explicit reviewer request.

3.2. Code critic (automated or critic-style, not a human teammate's explicit request): avoid changing code unless it is really required; otherwise reply `False positive:` with the reason.

## Step 6: Output
Reply with the text below only; the user pastes it into the PR.

6.1. Format: `<Prefix>: <what changed and where, or the concrete reason nothing changed>`
   - One paragraph; no line breaks, lists, quotes, apologies, or filler. Prefixes are capitalised on purpose (unlike `git-message`).
   - Always include a `file-name:line` reference; for multi-line code use a range, e.g. `handler.ts:20-25`.
   - When story context is supplied, include `!<id>` and a short requirement summary where it materially explains the change or no-change decision.

6.2. Prefix: use only these, the first that fits.
   - `Fixed:` real issue, code changed
   - `Added:` test, check, or comment added as requested
   - `Updated:` changed as suggested (behavior, wording, docs, rename, move, extract, revert)
   - `Removed:` code deleted as suggested
   - `Resolved:` already fixed by another change in this PR
   - `False positive:` flagged problem does not exist, with reason
   - `Already handled:` another layer, caller, or middleware covers it
   - `Won't fix:` valid or preference-based but deliberately not changed (trade-off, out of scope), with reason
   - `Acknowledged:` nit, preference, or verified-working; no change needed

Examples:
- `Fixed: !12399 requires the Admin option in the navigation bar, so it is now shown for admin users in nav.ts:58.`
- `False positive: the value is already validated by the caller in handler.ts:20, so a second check here would be redundant.`
