# install.ps1 - copy playbook files from a package into the current working directory.
#
# Usage (run from your target repo root):
#   powershell -ExecutionPolicy Bypass -File C:\path\to\odin-ai-playbook\scripts\install.ps1 -Package all [-Force]
#
# Parameters:
#   -Package <name>   Package profile to install (e.g. all). Required.
#   -Force            Overwrite existing playbook files. Project-owned files
#                     (see $ProjectOwned below) are never overwritten.
#
# Skills and agents are always installed, whatever the package. Their single
# source is .ai/skills/ and .ai/agents/ in this repo; they are copied to the
# folders each tool actually scans (see $SkillTargets and $AgentTargets below).
#
# Keep this file ASCII-only: Windows PowerShell 5.1 misreads UTF-8 without a BOM.

param(
    [Parameter(Mandatory = $true)]
    [string]$Package,

    [switch]$Force
)

$ErrorActionPreference = 'Stop'

# Written once as a starting point, then edited by the target project.
$ProjectOwned = @(
    '.kiro/steering/project.md',
    '.kiro/settings/mcp.json'
)

# .claude/skills: GitHub Copilot and Claude Code. .kiro/skills: Kiro.
$SkillTargets = @('.claude/skills', '.kiro/skills')

# Folder and file extension for Claude Code, GitHub Copilot, and Kiro.
$AgentTargets = @(
    @{ Dir = '.claude/agents'; Extension = '.md' },
    @{ Dir = '.github/agents'; Extension = '.agent.md' },
    @{ Dir = '.kiro/agents'; Extension = '.md' }
)

$PlaybookRoot = Split-Path -Parent $PSScriptRoot
$PackageDir   = Join-Path (Join-Path $PlaybookRoot 'packages') $Package
$SkillsDir    = Join-Path (Join-Path $PlaybookRoot '.ai') 'skills'
$AgentsDir    = Join-Path (Join-Path $PlaybookRoot '.ai') 'agents'
$TargetDir    = (Get-Location).ProviderPath

if (-not (Test-Path -LiteralPath $PackageDir -PathType Container)) {
    Write-Error "Package '$Package' not found at $PackageDir"
    exit 1
}

function Get-RelativePath {
    param([string]$Root, [string]$Path)
    return $Path.Substring($Root.Length).TrimStart('\', '/').Replace('\', '/')
}

function Install-PlaybookFile {
    param([string]$SrcFile, [string]$RelPath)
    $DestFile = Join-Path $TargetDir $RelPath

    if (Test-Path -LiteralPath $DestFile) {
        if ($ProjectOwned -contains $RelPath) {
            Write-Host "  KEEP (project-owned): $RelPath"
            return
        }
        if (-not $Force) {
            Write-Host "  SKIP (exists, use -Force to overwrite): $RelPath"
            return
        }
    }

    New-Item -ItemType Directory -Path (Split-Path -Parent $DestFile) -Force | Out-Null
    Copy-Item -LiteralPath $SrcFile -Destination $DestFile -Force
    Write-Host "  WRITE: $RelPath"
}

# -Force on Get-ChildItem includes dot-folders, which are hidden on macOS/Linux.
Write-Host "Installing package '$Package' into $TargetDir ..."
foreach ($Item in (Get-ChildItem -LiteralPath $PackageDir -Recurse -File -Force)) {
    Install-PlaybookFile $Item.FullName (Get-RelativePath $PackageDir $Item.FullName)
}

foreach ($SkillTarget in $SkillTargets) {
    Write-Host "Installing skills into $SkillTarget/ ..."
    # Only skill folders: .ai/skills/README.md is for playbook authors.
    foreach ($SkillDir in (Get-ChildItem -LiteralPath $SkillsDir -Directory)) {
        foreach ($Item in (Get-ChildItem -LiteralPath $SkillDir.FullName -Recurse -File -Force)) {
            Install-PlaybookFile $Item.FullName ("$SkillTarget/" + (Get-RelativePath $SkillsDir $Item.FullName))
        }
    }
}

foreach ($AgentTarget in $AgentTargets) {
    Write-Host "Installing agents into $($AgentTarget.Dir)/ ..."
    foreach ($Item in (Get-ChildItem -LiteralPath $AgentsDir -Filter '*.md' -File)) {
        Install-PlaybookFile $Item.FullName ($AgentTarget.Dir + '/' + $Item.BaseName + $AgentTarget.Extension)
    }
}

$OldSkills = Join-Path (Join-Path $TargetDir '.ai') 'skills'
if ((Test-Path -LiteralPath $OldSkills) -and ($TargetDir -ne $PlaybookRoot)) {
    Write-Host "Note: .ai/skills/ is left over from an older playbook version and no agent scans it."
    Write-Host "      Delete it once you have moved any skills of your own out of it."
}

Write-Host "Done."
