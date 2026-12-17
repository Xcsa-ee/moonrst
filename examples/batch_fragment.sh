#!/usr/bin/env sh
# F7.3 示例三（Unix）：目录批量转换为 HTML5 片段（--fragment）
# 用法：sh examples/batch_fragment.sh [源目录] [输出目录]
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$root"

src_dir="${1:-examples/samples}"
out_dir="${2:-examples/output/fragments}"
target="${MOON_TARGET:-wasm-gc}"
moon="${MOON_BIN:-moon}"

count=0
failed=0
# 用 find 保持 POSIX 兼容，不用 bash 专有特性
for f in $(find "$src_dir" -name '*.rst' -type f | sort); do
    count=$((count + 1))
    rel="${f#$src_dir/}"
    dest="$out_dir/$(echo "$rel" | sed 's/\.rst$/.html/')"
    mkdir -p "$(dirname -- "$dest")"
    if "$moon" run cmd/rst2html --target "$target" -- "$f" --fragment -o "$dest"; then
        echo "OK: $rel -> $dest"
    else
        echo "FAIL: $rel"
        failed=$((failed + 1))
    fi
done

echo "共 $count 个文件，失败 $failed 个"
[ "$failed" -eq 0 ]
