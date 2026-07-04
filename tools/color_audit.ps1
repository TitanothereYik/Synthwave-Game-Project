<#
.SYNOPSIS
    PRD_P00 AC-0.3 color-code audit script.
.DESCRIPTION
    Scans the Godot project (v-1.0/) for hex color literals matching
    #[0-9a-fA-F]{6}. Only scripts/core/constants.gd and assets/theme.tres are
    allowed to contain raw hex colors (SSOT SS5.1 / SS7 "centralized color
    constants" greybox constraint). Re-run this for every Phase per SSOT SS7
    and PRD_P00 SS7 test plan.
.EXAMPLE
    pwsh ./tools/color_audit.ps1
#>

param(
    [string]$ProjectRoot = (Join-Path $PSScriptRoot "..\v-1.0")
)

$ProjectRoot = (Resolve-Path $ProjectRoot).Path

$AllowList = @(
    "scripts\core\constants.gd",
    "assets\theme.tres"
) | ForEach-Object {
    $full = Join-Path $ProjectRoot $_
    if (Test-Path $full) { (Resolve-Path $full).Path }
}

$pattern = '#[0-9a-fA-F]{6}\b'

$hits = Get-ChildItem -Path $ProjectRoot -Recurse -File `
        -Include *.gd, *.tscn, *.tres, *.gdshader, *.cfg |
    Where-Object {
        $_.FullName -notin $AllowList -and $_.FullName -notmatch '\\\.godot\\'
    } |
    Select-String -Pattern $pattern

if ($hits) {
    Write-Host "AC-0.3 FAILED: found $($hits.Count) scattered color code(s):" -ForegroundColor Red
    foreach ($h in $hits) {
        Write-Host ("  {0}:{1}: {2}" -f $h.Path, $h.LineNumber, $h.Line.Trim())
    }
    exit 1
}

Write-Host "AC-0.3 PASSED: no scattered color codes outside constants.gd / theme.tres." -ForegroundColor Green
exit 0
