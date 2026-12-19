---
name: git-message
description: Writes a single-line, all-lowercase Git commit message with a type prefix. Use when asked to write, generate, or format a commit message.
---

# Git Message

Generate or suggest a commit message only when the user explicitly asks for one.

## Steps
1. If no context was given, read `git diff --staged`, or `git diff` if nothing is staged.
2. Pick the prefix: add, update (intended behavior/content change), fix (bug that existed before; review-feedback changes use the underlying change's prefix), refactor, remove, docs, style, test, chore.
3. Write one specific sentence naming only the main change and, briefly, why. Don't repeat the prefix as a verb.
4. Format it: all lowercase (keep file names as is), under 72 characters, no trailing period, no ticket numbers.

## Output
Exactly one line: `<prefix>: <what changed and, briefly, why>`. No quotes, body, or explanation.
