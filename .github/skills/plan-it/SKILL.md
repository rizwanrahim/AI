---
name: plan-it
description: Turns a story or bug (from chat, a markdown file, or an Azure DevOps ID) into an implementation plan with copy-paste-ready Before/After code per file, appended to the story's markdown file when one is given, otherwise shown in chat for approval. Use when asked to plan, scope, or break down a story, bug, or change.
---

# Plan It

## Steps
1. **Get the input.** Use the chat text or the given `.md` file. For an Azure DevOps ID, ask the user for an output `.md` path, then use the `azure-devops` skill (auth rules in `../shared/conventions.md`) and treat that file as the input `.md`. Never invent details; if something blocking is missing, ask once using `ask_user` (if it is unavailable, ask in chat and wait).
2. **Investigate minimally.** Find the closest existing example and follow its patterns. Open only files you will change or copy from, and re-read the exact lines you will quote in Before blocks. For bugs, locate the root cause before planning the fix.
3. **Write the plan.**
   - **Input was a `.md` file:** append the plan to that same file. Add a blank line, then the plan under a `## Plan` heading, and leave the existing content untouched. If a `## Plan` section already exists, replace only that section. Skip the plan's own `## Input` section, since the file is the input. Reply with one line only: `check the plan <filename.md>`.
   - **Otherwise:** show the plan in chat in the format below, then wait for approval. Do not save a file unless asked.
4. **Never edit source code while planning.** After approval, implement exactly the plan. Do not run or write tests until the user confirms the change works.

## Plan format
The `## Input` section is chat-only; omit it when appending to a `.md` file.

```
# <Title>

## Input
<type, ID, description, acceptance criteria / repro steps, and the user's request verbatim>

## Approach
<2-4 sentences; for bugs include the root cause; list assumptions>

## Code Changes

### path/to/File.ext (Modified)
What: <one line>
Why: <one line>
Before:
<exact existing lines + 3-5 lines of context>
After:
<replacement lines, ready to paste>

### path/to/NewFile.ext (New)
What: <one line>
Why: <one line>
<full file content>

## Commands
<migrations, installs, config keys, or "None">

## Verification
<how to test, including tests to add>
```

## Rules
- In chat, `## Input` comes first; in a `.md` file the existing content is the input and the plan starts at `## Plan`. One section per file, in the order changes should be applied.
- Put Before/After code in fenced code blocks with a language tag so it is copy-paste ready.
- Code must be complete: imports, registrations, and tests included. No `...` inside changed code.
- Before blocks must match the source exactly; show only changed lines plus context, not whole files.
- Small change (one or two files, few lines): use a compact plan with only Approach, Code Changes, and Verification.
- Reference code per **File references** in `../shared/conventions.md`.
- Be brief: no filler or repeated explanations.
