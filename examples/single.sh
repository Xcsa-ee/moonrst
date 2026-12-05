#!/usr/bin/env sh
# F7.3 示例一（Unix）：单文件转换
# 用法：sh examples/single.sh [in.rst] [out.html]
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"

src="${1:-examples/samples/hello.rst}"
out="${2:-examples/output/hello.html}"
target="${MOON_TARGET:-wasm-gc}"
moon="${MOON_BIN:-moon}"

mkdir -p "$(dirname -- "$out")"
echo "rst2html $src -> $out (target=$target)"
"$moon" run cmd/rst2html --target "$target" -- "$src" -o "$out"
echo "OK: $out"