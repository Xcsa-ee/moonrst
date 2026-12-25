#!/usr/bin/env sh
# 场景 2（流水线批量转换）：rst2html <in.rst> [-o out.html] + examples/batch.sh，
# 并验证读取失败与写入失败都返回非零退出码，可直接接入 CI 判定。
# 用法：sh examples/scenario_2/run.sh [输出目录]
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
cd "$root"

out_dir="${1:-examples/output/scenario_2}"
target="${MOON_TARGET:-wasm-gc}"
moon="${MOON_BIN:-moon}"

rm -rf "$out_dir"
mkdir -p "$out_dir"

echo "STEP 1: sh examples/batch.sh examples/samples $out_dir"
sh examples/batch.sh examples/samples "$out_dir"

echo "STEP 2: $moon run cmd/rst2html --target $target -- examples/samples/hello.rst -o $out_dir/hello-single.html"
"$moon" run cmd/rst2html --target "$target" -- examples/samples/hello.rst -o "$out_dir/hello-single.html"
if [ ! -s "$out_dir/hello-single.html" ]; then
    echo "FAIL: single output missing"
    exit 1
fi
echo "OK: single -> $out_dir/hello-single.html"

echo "STEP 3: read failure must be non-zero"
set +e
"$moon" run cmd/rst2html --target "$target" -- "$out_dir/does-not-exist.rst" >/dev/null 2>&1
rc_read=$?
"$moon" run cmd/rst2html --target "$target" -- examples/samples/hello.rst -o "$out_dir/no-such-dir/out.html" >/dev/null 2>&1
rc_write=$?
set -e

echo "read failure exit=$rc_read (expected non-zero)"
echo "write failure exit=$rc_write (expected non-zero)"
if [ "$rc_read" -eq 0 ]; then
    echo "FAIL: read failure returned 0"
    exit 1
fi
if [ "$rc_write" -eq 0 ]; then
    echo "FAIL: write failure returned 0"
    exit 1
fi

echo "scenario_2: batch OK, single -o OK, read failure exit=$rc_read, write failure exit=$rc_write"
