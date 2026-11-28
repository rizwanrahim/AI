---
name: project-conventions
description: Inspects a project's existing React, ASP.NET Web API, and SQL/DACPAC patterns and proposes project-specific Copilot instructions. Use when asked to set up or update project coding conventions.
---

# Project Conventions

## Steps
1. Inspect existing Copilot instructions and representative project files. Identify the stacks present and the relevant structure, naming, formatting, and implementation patterns.
2. Propose concise, actionable conventions supported by file references. Exclude secrets, assumptions, and patterns not established by the code. Note conflicting or unclear patterns instead of choosing one.
3. Show the proposed instructions and ask for approval. Do not write files before approval.
4. After approval, add or update a clearly marked `Project Conventions` section in `.github/copilot-instructions.md`, preserving unrelated instructions. Create the file only if it does not exist.
5. Report the updated file and any unresolved ambiguities.
