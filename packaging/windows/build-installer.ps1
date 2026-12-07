# Builds the release binary, stages a portable tree, and compiles the Inno Setup installer.
# Usage: packaging/windows/build-installer.ps1 [-Version 0.1.0] [-SkipBuild] [-OutputDirectory dist]
[CmdletBinding()]
param(
    [string]$Version = '',
    [ValidateSet('x64')][string]$Arch = 'x64',
    [switch]$SkipBuild,
    [string]$OutputDirectory = 'dist',
    [string]$IsccPath = ''
)

$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..\..')
Push-Location $root
try {
    $portableArgs = @{
        OutputDirectory = $OutputDirectory
    }
    if ($Version) { $portableArgs['Version'] = $Version }
    if ($SkipBuild) { $portableArgs['SkipBuild'] = $true }
    & (Join-Path $PSScriptRoot 'package-portable.ps1') @portableArgs
    if ($LASTEXITCODE -ne 0) { throw 'package-portable.ps1 failed' }

    if (-not $Version) {
        $cargoToml = Get-Content (Join-Path $root 'Cargo.toml') -Raw
        if ($cargoToml -notmatch '(?m)^version = "([0-9]+\.[0-9]+\.[0-9]+)"') {
            throw 'Could not read version from Cargo.toml'
        }
        $Version = $Matches[1]
    }

    $stage = Join-Path $OutputDirectory "github-actions-editor-$Version-windows-x64"
    if (-not (Test-Path (Join-Path $stage 'github-actions-editor.exe'))) {
        throw "Staged binary missing under $stage"
    }

    $iscc = @(
        $IsccPath
        $env:ISCC
        (Get-Command iscc.exe -ErrorAction SilentlyContinue).Source
        'C:\Users\rjamd\AppData\Local\Programs\Inno Setup 6\ISCC.exe'
        foreach ($v in 7, 6) {
            "${env:ProgramFiles(x86)}\Inno Setup $v\ISCC.exe"
            "$env:ProgramFiles\Inno Setup $v\ISCC.exe"
            "$env:LOCALAPPDATA\Programs\Inno Setup $v\ISCC.exe"
        }
    ) | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -First 1
    if (-not $iscc) {
        throw 'Inno Setup (ISCC.exe) not found. Install: winget install JRSoftware.InnoSetup'
    }

    $outDir = Join-Path $root $OutputDirectory
    New-Item -ItemType Directory -Force -Path $outDir | Out-Null
    $stageFull = (Resolve-Path $stage).Path
    $outFull = (Resolve-Path $outDir).Path

    & $iscc "/DAppVersion=$Version" "/DArch=$Arch" "/DSourceDir=$stageFull" "/DOutputDir=$outFull" `
        (Join-Path $PSScriptRoot 'github-actions-editor.iss')
    if ($LASTEXITCODE -ne 0) { throw 'ISCC failed' }

    $setup = Join-Path $outDir "github-actions-editor-$Version-windows-$Arch-setup.exe"
    if (-not (Test-Path $setup)) { throw "Installer not found: $setup" }
    $hash = (Get-FileHash $setup -Algorithm SHA256).Hash.ToLowerInvariant()
    [System.IO.File]::WriteAllText(
        "$setup.sha256",
        "$hash  $(Split-Path $setup -Leaf)`n",
        [System.Text.UTF8Encoding]::new($false)
    )
    Write-Host "Created installer: $setup"
    Get-Item $setup, "$setup.sha256"
}
finally {
    Pop-Location
}