---
name: plan-it
description: Turns a story or bug into an implementation plan with Before/After code per file. Use when asked to plan, scope, or break down a story, bug, or change.
---

# Plan It

## Steps
1. Get the input: the chat text or the given `.md` file. Never invent details; if something blocking is missing, ask once using `ask_user` (if it is unavailable, ask in chat and wait).
2. Investigate minimally. Find the closest existing example and follow its patterns. Open only files you will change or copy from, and re-read the exact lines you will quote in Before blocks. For bugs, locate the root cause before planning the fix.
3. Write the plan using **Plan format** below.
4. Deliver the plan (see **Output**).
5. Never edit source code while planning. After approval, implement exactly the plan.

## Plan format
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

## Callers (backend changes only)
<one call chain per line, from API down to the changed item, using " > ". Wrap the API route, every method, and the SP name each in its own backticks:
`API route` > `Method1` > `Method2` > `SP_Name` (changed item is an SP)
`API route` > `Method1` > `Method2` (changed item is Method2)
Non-API entry points use the same format, starting from the trigger: `AzureFunction FunctionName` > `Method1` > `SP_Name`, likewise for background jobs, timers, queue/service bus handlers, or other services>
```

## Rules
- One section per file, in the order changes should be applied.
- Put Before/After code in fenced code blocks with a language tag so it is copy-paste ready.
- Code must be complete: imports, registrations, and tests included. No `...` inside changed code.
- Before blocks must match the source exactly; show only changed lines plus context, not whole files.
- Small change (one or two files, few lines): use a compact plan with only Approach, Code Changes, and Verification.
- Large modified files: describe the change and show only the key lines instead of full Before/After. New files always get full content.
- If the plan changes backend code (SQL stored procedure or Web API method), end the plan with a `## Callers` section (also in compact plans). Search the codebase to trace each changed SP/method up to every entry point that calls it: API endpoints and also Azure Functions, background jobs, or any other backend caller (search the whole repo, not just the API project), and write each as a chain `API route` > `Method1` > `Method2` > `SP_Name`, with each API route, method, and SP name in its own backticks (end at the changed method if no SP is changed); one line per distinct chain. Skip the section for frontend-only plans. Never guess; write "No callers found" if none.
- Reference code per **File references** in `../conventions.md`.

## Output
Pick the flow that matches the input.

4.1. Input was a `.md` file:
   - Append the plan under a `## Plan` heading after a blank line. Leave existing content untouched.
   - If `## Plan` already exists, replace only that section.
   - Omit the plan's `## Input` section (the file is the input).
   - Reply with one line only: `check the plan <filename.md>`.

4.2. Input was chat:
   - Show the plan in chat, starting with `## Input`, then wait for approval.
   - Do not save a file unless asked.
