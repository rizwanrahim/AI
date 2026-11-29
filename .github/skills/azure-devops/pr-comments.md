# Fetch PR Comments

Follow the **Auth** rules in `SKILL.md` (PAT scope: Code - Read) and **File references** in `../shared/conventions.md`.

## Input
PR URL `https://dev.azure.com/{org}/{project}/_git/{repo}/pullrequest/{id}`.

## Workflow
1. Run the script next to this file: `.\get-pr-comments.ps1 -Url <pr-url>`
2. Show its output as is, one line per comment: `<user>: <filename> - <comment>` (e.g. `Rizwan: nav-bar.tsx - align the login button to right corner`).
3. End with: `Found <n> active comments. Say "resolve them" to start.` Then stop. Do not read code or edit; resolving is handled by the `resolve-comment` skill.
