#!/usr/bin/env sh
# 场景 3（应用内即时渲染）：直接调用库 API，不经过 CLI 子进程。
# 用法：sh examples/scenario_3/run.sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
cd "$root"

target="${MOON_TARGET:-wasm-gc}"
moon="${MOON_BIN:-moon}"
echo "STEP: $moon run examples/scenario_3 --target $target"
"$moon" run examples/scenario_3 --target "$target"
