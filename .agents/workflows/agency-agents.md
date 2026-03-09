---
description: How to convert, install, lint, and sync Agency Agents in Antigravity
---

# Agency Agents Workflow

## Convert & Install (after adding/editing agents)

```powershell
// turbo
cd "c:\Users\NFB\Downloads\2026_03_Agents Agency AntiGravity"
powershell -ExecutionPolicy Bypass -File ".\scripts\convert.ps1"
powershell -ExecutionPolicy Bypass -File ".\scripts\install.ps1"
```

## Lint all agents (quality check)

```powershell
// turbo
cd "c:\Users\NFB\Downloads\2026_03_Agents Agency AntiGravity"
powershell -ExecutionPolicy Bypass -File ".\scripts\lint.ps1"
```

## Sync with upstream (get new agents from original repo)

```powershell
cd "c:\Users\NFB\Downloads\2026_03_Agents Agency AntiGravity"
git fetch upstream
git merge upstream/main
```

Then re-run convert & install above.

## Commit & push your changes

```powershell
cd "c:\Users\NFB\Downloads\2026_03_Agents Agency AntiGravity"
git add -A
git commit -m "your commit message"
git push origin main
```

## Activate an agent in Antigravity

Reference the agent by its slug in any Antigravity conversation:

```
Use the agency-frontend-developer skill to review this component.
Use the agency-reality-checker skill to validate production readiness.
Use the agency-growth-hacker skill to plan user acquisition.
```

## Available agent slugs

Run this to list all installed agents:

```powershell
// turbo
(Get-ChildItem "C:\Users\NFB\.gemini\antigravity\skills\agency-*" -Directory).Name | Sort-Object
```
