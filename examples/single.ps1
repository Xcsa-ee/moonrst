#!/usr/bin/env pwsh
# F7.3 示例一：单文件转换
# 用法：pwsh examples/single.ps1 [-Source <in.rst>] [-Out <out.html>]
param(
    [string]$Source = "examples/samples/hello.rst",
    [string]$Out = "examples/output/hello.html"
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
Set-Location $root

$target = if ($env:MOON_TARGET) { $env:MOON_TARGET } else { "wasm-gc" }
$moon = if ($env:MOON_BIN) { $env:MOON_BIN } else { "moon" }

New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Out) | Out-Null

Write-Host "rst2html $Source -> $Out (target=$target)"
& $moon run cmd/rst2html --target $target -- $Source -o $Out
if ($LASTEXITCODE -ne 0) {
    throw "rst2html 失败，退出码 $LASTEXITCODE"
}
Write-Host "OK: $Out"