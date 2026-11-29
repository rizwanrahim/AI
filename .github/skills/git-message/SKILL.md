---
name: git-message
description: Writes a single-line, all-lowercase Git commit message with a type prefix. Use when asked to write, generate, or format a commit message.
---

# Git Message

Output exactly one line and nothing else (no quotes, no explanation, no code fence):

`<prefix>: <what changed and, briefly, why>`

## Rules
- Single line: no body, footer, line breaks, or lists.
- All lowercase, including product names (`azure-devops`, not `Azure DevOps`). Keep file names as they are (`spread.ts`).
- Under 72 characters, no trailing period, no ticket numbers unless asked.
- Be specific; never "fix bug" or "update code".
- Several changes: one sentence naming only the main change, with its prefix.
- No context given: read `git diff --staged` first, or `git diff` if nothing is staged.
- `fix:` only for a bug that existed before; `update:` for intended behavior or content changes. Changes made only to address review feedback use the prefix of the underlying change (`fix:` if it corrects a defect, else `update:`).
- Don't repeat the prefix as a verb (`add: x`, not `add: create x`).

## Prefixes
`add`, `update`, `fix`, `refactor`, `remove`, `docs`, `style`, `test`, `chore` (config, deps, tooling).

## Example
`fix: null reference in auth middleware when token header is missing`
