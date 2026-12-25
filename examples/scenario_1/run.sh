#!/usr/bin/env sh
# 场景 1（静态文档站生成）：rst2html --fragment 批量生成 HTML5 片段。
# 用法：sh examples/scenario_1/run.sh [源目录] [输出目录]
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
cd "$root"

src_dir="${1:-examples/samples}"
out_dir="${2:-examples/output/scenario_1}"
target="${MOON_TARGET:-wasm-gc}"
moon="${MOON_BIN:-moon}"

mkdir -p "$out_dir"
count=0
for f in $(find "$src_dir" -name '*.rst' -type f | sort); do
    rel="${f#$src_dir/}"
    dest="$out_dir/$(echo "$rel" | sed 's/\.rst$/.html/')"
    mkdir -p "$(dirname -- "$dest")"
    echo "STEP: $moon run cmd/rst2html --target $target -- $f --fragment -o $dest"
    "$moon" run cmd/rst2html --target "$target" -- "$f" --fragment -o "$dest"
    if grep -qi '<!DOCTYPE' "$dest"; then
        echo "FAIL: $rel -> $dest contains <!DOCTYPE html>"
        exit 1
    fi
    echo "OK: $rel -> $dest (HTML5 fragment, no <!DOCTYPE html>)"
    count=$((count + 1))
done

echo "scenario_1: $count fragment(s) generated, failed 0; python/docutils not invoked"
[ "$count" -gt 0 ]
