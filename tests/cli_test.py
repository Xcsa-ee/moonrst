#!/usr/bin/env python3
"""F6.7 端到端检查：`rst2html <in.rst> [-o out.html]` 三种调用形态。

用法：
    python tests/cli_test.py

环境变量：
    MOON_CLI  CLI 调用前缀，默认 "moon run cmd/rst2html --target wasm-gc --"
"""

import os
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CLI = os.environ.get("MOON_CLI", "moon run cmd/rst2html --target wasm-gc --")

SRC = "Title\n=====\n\nA paragraph with *em*.\n"


def run(args, stdin=None):
    cmd = [*CLI.split(), *args]
    return subprocess.run(
        cmd,
        cwd=ROOT,
        input=stdin,
        capture_output=True,
        text=True,
        encoding="utf-8",
    )


def check(name, cond, detail=""):
    if cond:
        print(f"PASS {name}")
        return True
    print(f"FAIL {name}")
    if detail:
        print("  " + detail.replace("\n", "\n  ")[:800])
    return False


def main() -> int:
    ok = True
    with tempfile.TemporaryDirectory() as tmp:
        src = Path(tmp) / "in.rst"
        out = Path(tmp) / "out.html"
        src.write_text(SRC, encoding="utf-8")

        # 1) 文件 → 标准输出
        got = run([str(src)])
        ok &= check(
            "F6.7 文件到 stdout",
            got.returncode == 0 and "<!DOCTYPE html>" in got.stdout,
            got.stderr,
        )

        # 2) 文件 → -o 输出文件
        got = run([str(src), "-o", str(out)])
        body = out.read_text(encoding="utf-8") if out.exists() else ""
        ok &= check(
            "F6.7 -o 输出文件",
            got.returncode == 0 and "<em>em</em>" in body,
            got.stderr,
        )

        # 3) --fragment 只出 body 片段
        got = run([str(src), "--fragment"])
        ok &= check(
            "F6.7 --fragment",
            got.returncode == 0 and "<!DOCTYPE" not in got.stdout and "<p>" in got.stdout,
            got.stdout + got.stderr,
        )

        # 4) 缺失文件 → 非零退出并给出可读错误
        got = run([str(Path(tmp) / "nope.rst")])
        ok &= check(
            "F6.7 读失败报错",
            got.returncode != 0 and "cannot read" in (got.stderr + got.stdout),
            got.stderr + got.stdout,
        )

        # 5) 无参数 → 打印用法
        got = run([])
        ok &= check(
            "F6.7 无参数打印 usage",
            "usage" in (got.stdout + got.stderr).lower(),
            got.stdout + got.stderr,
        )

    print()
    print("CLI 检查全部通过" if ok else "CLI 检查存在失败项")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())