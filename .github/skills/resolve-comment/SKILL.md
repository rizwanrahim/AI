---
name: resolve-comment
description: Replies to PR review comments with a short status-prefixed reply, fixing code first if needed. Use when asked to resolve, address, or reply to PR review comments.
---

# Resolve PR Review Comment

Uses `../conventions.md` (**File references**).

## Input
The review comment(s) already in chat (pasted text or a screenshot).
Optional story context: a work-item `.md` file or acceptance criteria in chat. If none is supplied, skip Story Context.

## Story Context
- Read the supplied story before judging a comment. Cite requirements as `!<id>`; if a comment contradicts one, say which, or ask.
- Never invent acceptance criteria or a work-item reference that was not supplied.

## Workflow (per comment)
1. Read the full thread and the code it points to, including callers and middleware.
2. Decide if it is valid. Change code only for a real bug, security risk, performance issue, broken requirement, or an explicit reviewer request. If the comment comes from a code critic (automated or critic-style reviewer, not a human teammate's explicit request), avoid changing code unless it is really required; otherwise reply `False positive:` with the reason.
3. If a change is needed, make a focused fix touching only what was asked; run the smallest relevant build only. Only if the reviewer asked for a test, use the `unit-test` skill.
4. If no change is needed, edit nothing.
5. Output the reply as text for the user to paste into the PR. Never post it to the PR yourself.

## Reply format
`<Prefix>: <what changed and where, or the concrete reason nothing changed>`
- One paragraph; no line breaks, lists, quotes, apologies, or filler. Prefixes are capitalised on purpose (unlike `git-message`).
- Always include a `file-name:line` reference.
- When story context is supplied, include `!<id>` and a short requirement summary where it materially explains the change or no-change decision.
- Example: `Fixed: !12399 requires the Admin option in the navigation bar, so it is now shown for admin users in nav.ts:58.`
- When the code spans multiple lines, reference a range, e.g. `handler.ts:20-25`.
- Example: `False positive: the value is already validated by the caller in handler.ts:20, so a second check here would be redundant.`

## Prefixes
Use only these; pick the first that fits.
- `Fixed:` real issue, code changed
- `Added:` test, check, or comment added as requested
- `Updated:` changed as suggested (behavior, wording, docs, rename, move, extract, revert)
- `Removed:` code deleted as suggested
- `Resolved:` already fixed by another change in this PR
- `False positive:` flagged problem does not exist, with reason
- `Already handled:` another layer, caller, or middleware covers it
- `Won't fix:` valid or preference-based but deliberately not changed (trade-off, out of scope), with reason
- `Acknowledged:` nit, preference, or verified-working; no change needed
