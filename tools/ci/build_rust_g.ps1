param(
    [Parameter(Mandatory = $true)]
    [string]$OutputPath
)

$ErrorActionPreference = 'Stop'
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$dependencies = Get-Content (Join-Path $repoRoot 'dependencies.sh') -Raw
$version = [regex]::Match($dependencies, '(?m)^export RUST_G_VERSION=(.*)$').Groups[1].Value.Trim()
$commit = [regex]::Match($dependencies, '(?m)^export RUST_G_COMMIT=(.*)$').Groups[1].Value.Trim()
$toolchain = [regex]::Match($dependencies, '(?m)^export RUST_G_TOOLCHAIN_VERSION=(.*)$').Groups[1].Value.Trim()
$buildRoot = Join-Path ([System.IO.Path]::GetTempPath()) "bluemoon-rust-g-$PID"

try {
    New-Item -ItemType Directory -Path $buildRoot | Out-Null
    git clone --quiet --depth 1 --branch $version https://github.com/tgstation/rust-g.git (Join-Path $buildRoot 'rust-g')
    $actualCommit = (git -C (Join-Path $buildRoot 'rust-g') rev-parse HEAD).Trim()
    if ($actualCommit -ne $commit) {
        throw "rust-g $version points to $actualCommit, expected $commit"
    }
    git -C (Join-Path $buildRoot 'rust-g') apply --check (Join-Path $repoRoot 'tools\rust_g\explosion.patch')
    git -C (Join-Path $buildRoot 'rust-g') apply (Join-Path $repoRoot 'tools\rust_g\explosion.patch')
    rustup run $toolchain cargo build --release --target i686-pc-windows-msvc --locked
    Copy-Item (Join-Path $buildRoot 'rust-g\target\i686-pc-windows-msvc\release\rust_g.dll') $OutputPath -Force
}
finally {
    Remove-Item $buildRoot -Recurse -Force -ErrorAction SilentlyContinue
}
