---
name: project-conventions
description: Inspects a project's existing React, ASP.NET Web API, and SQL/DACPAC patterns and proposes project-specific Copilot instructions. Use when asked to set up or update project coding conventions.
---

# Project Conventions

## Steps
1. Inspect existing Copilot instructions and representative files per stack present (React, ASP.NET Web API, SQL/DACPAC). Check, per stack: folder structure, naming, formatting, error handling, data access/state, and test layout. Cite files as `file-name:line`.
2. Propose concise conventions backed by those references. Exclude secrets, assumptions, and unestablished patterns; note conflicts instead of choosing one.
3. Show the proposal and ask for approval. Write nothing before approval.
4. After approval, write one `.github/instructions/<stack>.instructions.md` per stack with an `applyTo` front-matter glob (React: `**/*.{ts,tsx}`, Web API: `**/*.cs`, SQL: `**/*.sql`), so each loads only for matching files. Preserve existing files; add a `Project Conventions` section to `.github/copilot-instructions.md` only for cross-stack rules.
5. Report the files written and any unresolved ambiguities (see **Output**).

## Output
- Before approval: the proposal, then a request for approval.
- After approval: the files written and any unresolved ambiguities.
