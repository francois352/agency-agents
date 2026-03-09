<#
.SYNOPSIS
  Install Agency agent skills to Antigravity skills directory.

.DESCRIPTION
  Copies generated SKILL.md files from integrations/antigravity/ to
  ~/.gemini/antigravity/skills/ for global availability.

.EXAMPLE
  .\scripts\install.ps1
#>

$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $PSCommandPath
$RepoRoot = Split-Path -Parent $ScriptDir
$SourceDir = Join-Path (Join-Path $RepoRoot "integrations") "antigravity"
$TargetDir = Join-Path $env:USERPROFILE ".gemini\antigravity\skills"

if (-not (Test-Path $SourceDir)) {
    Write-Host "[ERR] No generated skills found. Run convert.ps1 first." -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "The Agency -- Antigravity Skill Installer" -ForegroundColor Cyan
Write-Host "  Source: $SourceDir"
Write-Host "  Target: $TargetDir"
Write-Host ""

$skillDirs = Get-ChildItem -Path $SourceDir -Directory | Where-Object { $_.Name -like "agency-*" }
$count = 0

foreach ($dir in $skillDirs) {
    $targetSkillDir = Join-Path $TargetDir $dir.Name
    
    if (-not (Test-Path $targetSkillDir)) {
        New-Item -ItemType Directory -Path $targetSkillDir -Force | Out-Null
    }
    
    Copy-Item -Path (Join-Path $dir.FullName "SKILL.md") -Destination $targetSkillDir -Force
    $count++
    Write-Host "  [OK]  $($dir.Name)" -ForegroundColor Green
}

Write-Host ""
Write-Host "Done. Installed $count skills to $TargetDir" -ForegroundColor Green
