---
name: git-message
description: Writes a single-line Git commit message with no line breaks or bullet points. Use when asked to write, generate, or format a commit message.
---

# Git Message

Output exactly one line and nothing else (no quotes, no explanation, no code fence).

**The whole line must be lowercase. Never use capital letters, even for product names or acronyms: write `azure-devops`, never `Azure DevOps`.** Do not repeat the prefix as a verb (write `add: x`, not `add: create x`).

Format:

`<prefix>: <what changed and, briefly, why>`

## Rules

- Single line only: no line breaks, no body or footer, no bullet points or lists.
- If there are several changes, summarize them in one sentence and choose the prefix for the main one.
- Always use lowercase only. Write multi-word names hyphenated in lowercase (e.g. `azure-devops`, not `Azure DevOps`). Keep file names as they are (e.g. `spread.ts`).
- Keep it short, ideally under 72 characters. No trailing period.
- Be specific. Avoid vague text like "fix bug" or "update code".
- Do not add ticket or issue numbers unless asked.

## Prefixes

- `add:` new files, features, or tests
- `update:` changes to existing behavior or content
- `fix:` bug or error corrections
- `refactor:` restructuring with no behavior change
- `remove:` deleting code, files, or dependencies
- `docs:` documentation-only changes
- `style:` formatting-only changes
- `test:` adding or updating tests
- `chore:` configs, dependencies, tooling

## Examples

- `fix: null reference error in auth middleware when token header is missing`
- `add: dark mode toggle to settings panel`
- `refactor: simplify date formatting in invoice.ts`

## Wrong vs right

- wrong: `add: create scripts for fetching Azure DevOps work items and handling test fixes`
- right: `add: azure-devops work item fetch script and fix-test skill`