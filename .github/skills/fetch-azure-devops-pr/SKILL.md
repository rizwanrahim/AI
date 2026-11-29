---
name: fetch-azure-devops-pr
description: Lists active comment threads of an Azure DevOps pull request from its URL. Use when the user gives a PR URL and asks to fetch, list, or show its review comments.
---

# Fetch PR Comments

Uses `../shared/conventions.md` (**Azure DevOps auth**, **File references**). PAT scope: Code - Read.

## Input
PR URL `https://dev.azure.com/{org}/{project}/_git/{repo}/pullrequest/{id}`.

## Workflow
1. Run the script next to this file: `.\get-pr-comments.ps1 -Url <pr-url>`
2. Show its output as is, one line per comment: `<user>: <filename> - <comment>` (e.g. `Rizwan: nav-bar.tsx - align the login button to right corner`).
3. End with: `Found <n> active comments. Say "resolve them" to start.` Then stop. Do not read code or edit; resolving is handled by the `resolve-comment` skill.
