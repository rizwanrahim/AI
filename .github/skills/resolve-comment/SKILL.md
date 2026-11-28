---
name: resolve-comment
description: Replies to PR review comments with a short status-prefixed reply, fixing code first if needed. Use when asked to resolve, address, or reply to PR review comments.
---

# Resolve PR Review Comment

Uses `../shared/conventions.md` (**Azure DevOps auth**, **File references**).

## Input modes
- **Screenshot:** read the comment(s) from the image, then go to Story Context.
- **PR URL** `https://dev.azure.com/{org}/{project}/_git/{repo}/pullrequest/{id}`: run Fetch, then **stop and wait** until the user says "resolve them". Do not read code or edit before Story Context.
- **Story context:** accept a work-item `.md` file or relevant story ID/acceptance criteria from chat. If no story or work-item context is provided, skip it and continue without calling Azure DevOps. If story context is supplied but only an ID/URL is provided, ask for an output `.md` path if needed, then use the `azure-devops` skill.

## Story Context
1. Read the supplied story Markdown or acceptance criteria before deciding whether a comment is valid.
2. Use `!<id>` when the reply refers to a work-item requirement.
3. If a comment contradicts the story, explain which requirement it conflicts with or ask for clarification.
4. If a comment matches the story, cite the relevant requirement briefly in the reply where useful.
5. Do not invent acceptance criteria or infer a work-item reference that was not supplied.

## Fetch (URL only, PAT scope: Code - Read)
1. Run the script next to this file: `.\get-pr-comments.ps1 -Url <pr-url>`
2. Show its numbered output as is (thread id, `file:line`, author, text).
3. End with: `Found <n> active comments. Say "resolve them" to start.` Then stop.

## Workflow (per comment)
1. Read the full thread and the code it points to, including callers and middleware.
2. Decide if it is valid. Change code only for a real bug, security risk, performance issue, broken requirement, or an explicit reviewer request.
3. If a change is needed, make a focused fix touching only what was asked; run the smallest relevant build only. Run tests only if the reviewer asked for one (step 4).
4. If a test is requested, use the `unit-test` skill (`../unit-test/SKILL.md`).
5. If no change is needed, edit nothing.
6. Output the reply as text for the user to paste into the PR. Never post it to the PR yourself.

## Reply format
`<Prefix>: <what changed and where, or the concrete reason nothing changed>`
- One paragraph; no line breaks, lists, quotes, apologies, or filler. Prefixes are capitalised on purpose (unlike `git-message`).
- Always include a `file-name:line` reference.
- When story context is supplied, include `!<id>` and a short requirement summary where it materially explains the change or no-change decision.
- Example: `Fixed: !12399 requires the Admin option to appear in the navigation bar, so it is now shown for admin users in nav.ts:58.`

## Prefixes
- `Fixed:` real issue, code changed
- `Added:` new test, check, or comment added as requested
- `Updated:` behavior, naming, or docs changed as suggested
- `Removed:` code deleted as suggested
- `Resolved:` already handled by another change or a combined fix
- `No change:` not applied (invalid, handled upstream, or by design), with reason
- `Question:` unclear; needs clarification before any change
- `Deferred:` valid but out of scope for this PR, with reason

## Examples
Fixed: added a null check before dereferencing the response in `client.ts:58`.

No change: the value is already validated by the caller in `handler.ts:20`, so a second check here would be redundant.

Question: should the retry limit in `client.ts:75` come from config or stay hardcoded at 3?

Deferred: valid, but moving this to a shared helper touches `api.ts:12` and several other modules, so it is out of scope for this PR.
