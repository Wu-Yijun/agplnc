# AGPLNC Repository Setup Script (Windows PowerShell 5.1 & PowerShell 7+)
# Usage:
#   irm https://raw.githubusercontent.com/wu-yijun/agplnc/v1.0.0/install.ps1 | iex
#   $env:AGPLNC_HOLDER="Jane Doe"; $env:AGPLNC_FORCE="1"; irm https://raw.githubusercontent.com/wu-yijun/agplnc/v1.0.0/install.ps1 | iex

[CmdletBinding()]
param(
    [string]$Holder  = $env:AGPLNC_HOLDER,
    [string]$Project = $env:AGPLNC_PROJECT,
    [string]$Year    = $env:AGPLNC_YEAR,
    [string]$Ref     = $(if ($env:AGPLNC_REF)  { $env:AGPLNC_REF }  else { "v1.0.0" }),
    [string]$Repo    = $(if ($env:AGPLNC_REPO) { $env:AGPLNC_REPO } else { "wu-yijun/agplnc" }),
    [switch]$Force   = ($env:AGPLNC_FORCE -eq "1"),
    [switch]$DryRun  = ($env:AGPLNC_DRY_RUN -eq "1")
)

$ErrorActionPreference = "Stop"

# Ensure TLS 1.2 on Windows PowerShell 5.1
try {
    [System.Net.ServicePointManager]::SecurityProtocol = `
        [System.Net.ServicePointManager]::SecurityProtocol -bor [System.Net.SecurityProtocolType]::Tls12
} catch {}

if (-not $Year) {$Year = (Get-Date).Year.ToString()
}

if (-not $Holder) {
    if (Get-Command git -ErrorAction SilentlyContinue) {
        try { $Holder = (git config user.name 2>$null) } catch {}
    }
}
if (-not $Holder) {$Holder = "[COPYRIGHT HOLDER NAME]"
}

if (-not $Project) {$Project = Split-Path -Leaf (Get-Location).Path
}

if (-not (Test-Path ".git")) {
    Write-Warning "Current directory ($(Get-Location)) does not appear to be a Git repository root."
}

$BaseUrl = "https://raw.githubusercontent.com/$Repo/$Ref"
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

$Files = @(
    @{ Src = "AGPL-NC.txt";                             Dst = "LICENSE" }
    @{ Src = ".claudeignore";                           Dst = ".claudeignore" }
    @{ Src = "CLAUDE.md";                               Dst = "CLAUDE.md" }
    @{ Src = "CONTRIBUTING.md";                         Dst = "CONTRIBUTING.md" }
    @{ Src = ".github/PULL_REQUEST_TEMPLATE.md";        Dst = ".github/PULL_REQUEST_TEMPLATE.md" }
    @{ Src = ".github/ISSUE_TEMPLATE/config.yml";       Dst = ".github/ISSUE_TEMPLATE/config.yml" }
    @{ Src = ".github/ISSUE_TEMPLATE/bug_report.yml";   Dst = ".github/ISSUE_TEMPLATE/bug_report.yml" }
    @{ Src = ".github/ISSUE_TEMPLATE/feature_request.yml"; Dst = ".github/ISSUE_TEMPLATE/feature_request.yml" }
    @{ Src = ".github/workflows/agplnc-guard.yml";      Dst = ".github/workflows/agplnc-guard.yml" }
)

Write-Host "Installing AGPLNC ($Repo@$Ref)"
Write-Host "  Holder : $Holder"
Write-Host "  Project: $Project"
Write-Host "  Year   : $Year`n"
$Installed = 0
$Skipped = 0
foreach ($Item in $Files) {
    $Src = $Item.Src
    $Dst = $Item.Dst
    $DestPath = Join-Path (Get-Location).Path ($Dst -replace '/', [System.IO.Path]::DirectorySeparatorChar) 
    if ((Test-Path $DestPath) -and (-not $Force)) {
        Write-Host "  [skip]  $Dst (already exists; set `$env:AGPLNC_FORCE='1' or -Force to overwrite)"
        $Skipped++
        continue
    }

    if ($DryRun) {
        Write-Host "  [would] $Dst <-$Src"
        continue
    }

    $Url = "$BaseUrl/$Src"
    $RawContent = (Invoke-WebRequest -Uri$Url -UseBasicParsing).Content
    if ($RawContent -is [byte[]]) {
        $Content = [System.Text.Encoding]::UTF8.GetString($RawContent)
    } else {
        $Content = [string]$RawContent
    }

    # Normalize to LF and substitute placeholders literally
    $Content =$Content.Replace("`r`n", "`n") `
        .Replace("[YEAR]", $Year) `
        .Replace("[COPYRIGHT HOLDER NAME]", $Holder) `
        .Replace("[PROJECT NAME]", $Project)

    $ParentDir = Split-Path -Parent$DestPath
    if ($ParentDir -and (-not (Test-Path$ParentDir))) {
        New-Item -ItemType Directory -Path $ParentDir -Force | Out-Null
    }

    [System.IO.File]::WriteAllText($DestPath, $Content,$Utf8NoBom)
    Write-Host "  [ok]    $Dst"
    $Installed++
}

Write-Host "`nDone: $Installed installed, $Skipped skipped."
if ($Holder -eq "[COPYRIGHT HOLDER NAME]") {
    Write-Host "Note: replace [COPYRIGHT HOLDER NAME] in LICENSE."
}
Write-Host "Next: enable 'enforce-agplnc' as a required status check in GitHub Branch Protection."