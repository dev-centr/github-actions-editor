[CmdletBinding()]
param(
    [string]$Version = '',
    [string]$OutputDirectory = 'dist',
    [switch]$SkipBuild
)

$ErrorActionPreference = 'Stop'
$root = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$binName = 'github-actions-editor'
$exe = "$binName.exe"

Push-Location $root
try {
    if (-not $Version) {
        $cargoToml = Get-Content (Join-Path $root 'Cargo.toml') -Raw
        if ($cargoToml -notmatch '(?m)^version = "([0-9]+\.[0-9]+\.[0-9]+)"') {
            throw 'Could not read version from Cargo.toml workspace.package'
        }
        $Version = $Matches[1]
    }

    if (-not $SkipBuild) {
        cargo build --release
        if ($LASTEXITCODE -ne 0) { throw 'cargo build --release failed' }
    }

    $built = Join-Path $root "target\release\$exe"
    if (-not (Test-Path -LiteralPath $built)) {
        throw "Missing $built — build release first or omit -SkipBuild"
    }

    $stage = Join-Path $OutputDirectory "$binName-$Version-windows-x64"
    Remove-Item $stage -Recurse -Force -ErrorAction SilentlyContinue
    New-Item -ItemType Directory -Force -Path $stage | Out-Null

    Copy-Item -LiteralPath $built -Destination (Join-Path $stage $exe)
    foreach ($doc in @('README.adoc', 'CHANGELOG.adoc', 'LICENSE')) {
        $src = Join-Path $root $doc
        if (Test-Path -LiteralPath $src) { Copy-Item -LiteralPath $src -Destination $stage }
    }

    $zip = "$stage.zip"
    Remove-Item $zip -Force -ErrorAction SilentlyContinue
    Compress-Archive -Path "$stage\*" -DestinationPath $zip
    $hash = (Get-FileHash $zip -Algorithm SHA256).Hash.ToLowerInvariant()
    [System.IO.File]::WriteAllText(
        "$zip.sha256",
        "$hash  $(Split-Path $zip -Leaf)`n",
        [System.Text.UTF8Encoding]::new($false)
    )
    Write-Host "Created portable archive: $zip"
    Write-Host "Staged directory: $stage"
}
finally {
    Pop-Location
}