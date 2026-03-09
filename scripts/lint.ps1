<#
.SYNOPSIS
  Validate agent markdown files for quality and consistency.

.DESCRIPTION
  PowerShell-native alternative to lint-agents.sh.
  Checks YAML frontmatter (name, description, color) and recommended sections.

.EXAMPLE
  .\scripts\lint.ps1
  .\scripts\lint.ps1 -Files "engineering\engineering-frontend-developer.md"
#>

param(
    [string[]]$Files
)

$ErrorActionPreference = "Continue"
$ScriptDir = Split-Path -Parent $PSCommandPath
$RepoRoot = Split-Path -Parent $ScriptDir

$AgentDirs = @(
    "design", "engineering", "marketing", "product", "project-management",
    "testing", "support", "spatial-computing", "specialized"
)

$RequiredFields = @("name", "description", "color")
$RecommendedSections = @("Identity", "Core Mission", "Critical Rules")

$errors = 0
$warnings = 0
$passed = 0

function Lint-AgentFile {
    param([string]$FilePath)
    
    $content = Get-Content $FilePath -Raw -Encoding UTF8
    $lines = Get-Content $FilePath -Encoding UTF8
    $relPath = $FilePath.Replace($RepoRoot + "\", "")
    
    # Check frontmatter delimiters
    if ($lines[0].Trim() -ne "---") {
        Write-Host "  ERROR  $relPath : missing frontmatter opening ---" -ForegroundColor Red
        $script:errors++
        return
    }
    
    # Extract frontmatter
    $fmEnd = -1
    for ($i = 1; $i -lt $lines.Count; $i++) {
        if ($lines[$i].Trim() -eq "---") { $fmEnd = $i; break }
    }
    if ($fmEnd -lt 0) {
        Write-Host "  ERROR  $relPath : malformed frontmatter (no closing ---)" -ForegroundColor Red
        $script:errors++
        return
    }
    
    $frontmatter = ($lines[1..($fmEnd-1)]) -join "`n"
    
    # Check required fields
    foreach ($field in $RequiredFields) {
        if ($frontmatter -notmatch "(?m)^${field}:") {
            Write-Host "  ERROR  $relPath : missing field '$field'" -ForegroundColor Red
            $script:errors++
        }
    }
    
    # Extract body
    $body = ($lines[($fmEnd+1)..($lines.Count-1)]) -join "`n"
    
    # Check recommended sections
    foreach ($section in $RecommendedSections) {
        if ($body -notmatch $section) {
            Write-Host "  WARN   $relPath : missing section '$section'" -ForegroundColor Yellow
            $script:warnings++
        }
    }
    
    # Check body length
    $wordCount = ($body -split '\s+' | Where-Object { $_ }).Count
    if ($wordCount -lt 50) {
        Write-Host "  WARN   $relPath : body very short ($wordCount words)" -ForegroundColor Yellow
        $script:warnings++
    }
    
    if ($script:errors -eq 0) { $script:passed++ }
}

# Collect files
$filesToLint = @()

if ($Files -and $Files.Count -gt 0) {
    $filesToLint = $Files | ForEach-Object { Resolve-Path $_ }
} else {
    foreach ($dir in $AgentDirs) {
        $dirPath = Join-Path $RepoRoot $dir
        if (Test-Path $dirPath) {
            $filesToLint += Get-ChildItem -Path $dirPath -Filter "*.md" -File | Sort-Object Name | Select-Object -ExpandProperty FullName
        }
    }
}

if ($filesToLint.Count -eq 0) {
    Write-Host "No agent files found." -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "Linting $($filesToLint.Count) agent files..." -ForegroundColor Cyan
Write-Host ""

foreach ($file in $filesToLint) {
    Lint-AgentFile -FilePath $file
}

Write-Host ""
Write-Host "Results: $errors error(s), $warnings warning(s) in $($filesToLint.Count) files." -ForegroundColor White

if ($errors -gt 0) {
    Write-Host "FAILED: fix errors before merging." -ForegroundColor Red
    exit 1
} else {
    Write-Host "PASSED" -ForegroundColor Green
    exit 0
}
