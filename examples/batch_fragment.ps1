#!/usr/bin/env pwsh
# F7.3 示例三：目录批量转换为 HTML5 片段（--fragment）
# 用法：pwsh examples/batch_fragment.ps1 [-SourceDir examples/samples] [-OutDir examples/output/fragments]
param(
    [string]$SourceDir = "examples/samples",
    [string]$OutDir = "examples/output/fragments"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $root

$target = if ($env:MOON_TARGET) { $env:MOON_TARGET } else { "wasm-gc" }
$moon = if ($env:MOON_BIN) { $env:MOON_BIN } else { "moon" }

$files = Get-ChildItem -Path $SourceDir -Recurse -Filter *.rst -File
if ($files.Count -eq 0) {
    Write-Host "未找到 .rst 文件：$SourceDir"
    exit 0
}

$failed = 0
foreach ($f in $files) {
    $rel = $f.FullName.Substring((Resolve-Path $SourceDir).Path.Length).TrimStart('\', '/')
    $dest = Join-Path $OutDir ($rel -replace '\.rst$', '.html')
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dest) | Out-Null
    & $moon run cmd/rst2html --target $target -- $f.FullName --fragment -o $dest
    if ($LASTEXITCODE -ne 0) {
        Write-Host "FAIL: $($f.FullName)"
        $failed++
    } else {
        Write-Host "OK: $rel -> $dest"
    }
}

Write-Host "共 $($files.Count) 个文件，失败 $failed 个"
if ($failed -gt 0) { exit 1 }
