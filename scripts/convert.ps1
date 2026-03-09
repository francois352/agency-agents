<#
.SYNOPSIS
  Convert agency agent .md files into Antigravity SKILL.md format.

.DESCRIPTION
  PowerShell-native alternative to convert.sh for Windows users.
  Reads agent .md files from division directories and generates
  SKILL.md files to integrations/antigravity/skills/.

.EXAMPLE
  .\scripts\convert.ps1
  .\scripts\convert.ps1 -Tool antigravity
#>

param(
    [ValidateSet("antigravity","all")]
    [string]$Tool = "antigravity"
)

$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $PSCommandPath
$RepoRoot = Split-Path -Parent $ScriptDir
$OutDir = Join-Path $RepoRoot "integrations"
$Today = Get-Date -Format "yyyy-MM-dd"

$AgentDirs = @(
    "design", "engineering", "marketing", "product", "project-management",
    "testing", "support", "spatial-computing", "specialized", "strategy"
)

function Get-FrontmatterField {
    param([string]$Field, [string]$Content)
    if ($Content -match "(?m)^${Field}:\s*(.+)$") {
        return $Matches[1].Trim()
    }
    return $null
}

function Get-Body {
    param([string]$Content)
    # Strip leading frontmatter (between first and second ---)
    if ($Content -match '(?s)^---\r?\n.*?\r?\n---\r?\n(.*)$') {
        return $Matches[1]
    }
    return $Content
}

function ConvertTo-Slug {
    param([string]$Name)
    $slug = $Name.ToLower() -replace '[^a-z0-9]', '-' -replace '--+', '-' -replace '^-|-$', ''
    return $slug
}

function Convert-ToAntigravity {
    param([string]$FilePath)
    
    $content = Get-Content $FilePath -Raw -Encoding UTF8
    $firstLine = (Get-Content $FilePath -TotalCount 1).Trim()
    if ($firstLine -ne "---") { return $false }
    
    $name = Get-FrontmatterField -Field "name" -Content $content
    $description = Get-FrontmatterField -Field "description" -Content $content
    
    if (-not $name) { return $false }
    
    $slug = "agency-$(ConvertTo-Slug $name)"
    $body = Get-Body -Content $content
    
    $outDir = Join-Path (Join-Path $OutDir "antigravity") $slug
    $outFile = Join-Path $outDir "SKILL.md"
    
    if (-not (Test-Path $outDir)) {
        New-Item -ItemType Directory -Path $outDir -Force | Out-Null
    }
    
    $skillContent = @"
---
name: $slug
description: $description
risk: low
source: community
date_added: '$Today'
---
$body
"@
    
    Set-Content -Path $outFile -Value $skillContent -Encoding UTF8 -NoNewline
    return $true
}

# --- Main ---
Write-Host ""
Write-Host "The Agency -- PowerShell Converter" -ForegroundColor Cyan
Write-Host "  Repo:   $RepoRoot"
Write-Host "  Output: $OutDir"
Write-Host "  Tool:   $Tool"
Write-Host "  Date:   $Today"
Write-Host ""

$totalCount = 0

foreach ($dir in $AgentDirs) {
    $dirPath = Join-Path $RepoRoot $dir
    if (-not (Test-Path $dirPath)) { continue }
    
    $mdFiles = Get-ChildItem -Path $dirPath -Filter "*.md" -File | Sort-Object Name
    
    foreach ($file in $mdFiles) {
        $result = Convert-ToAntigravity -FilePath $file.FullName
        if ($result) {
            $totalCount++
            $name = Get-FrontmatterField -Field "name" -Content (Get-Content $file.FullName -Raw)
            Write-Host "  [OK]  $name" -ForegroundColor Green
        }
    }
}

Write-Host ""
Write-Host "Done. Converted $totalCount agents for Antigravity." -ForegroundColor Green
