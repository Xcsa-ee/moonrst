#!/usr/bin/env python3
"""F7.3–F7.6 工程项自检：示例、CI、README、许可证、模块元数据。

用法：python tests/engineering_check.py
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FAILS = []


def check(name, cond, detail=""):
    if cond:
        print(f"PASS {name}")
    else:
        print(f"FAIL {name}" + (f" :: {detail}" if detail else ""))
        FAILS.append(name)


def read(rel):
    p = ROOT / rel
    return p.read_text(encoding="utf-8") if p.exists() else ""


def main() -> int:
    # F7.3 可运行示例：单文件 + 目录批量（Windows / Unix 各一套）
    for rel in [
        "examples/single.ps1",
        "examples/batch.ps1",
        "examples/single.sh",
        "examples/batch.sh",
        "examples/samples/hello.rst",
    ]:
        check(f"F7.3 示例存在 {rel}", (ROOT / rel).exists())

    # F7.4 CI：三条命令齐全
    ci = read(".github/workflows/ci.yml")
    for cmd in ["moon fmt --check", "moon check --deny-warn", "moon test"]:
        check(f"F7.4 CI 含 {cmd}", cmd in ci)

    # F7.5 README：目标/安装/用法/示例/已知不支持项
    readme = read("README.md")
    for key in ["目标", "安装", "用法", "示例", "已知不支持"]:
        check(f"F7.5 README 含「{key}」", key in readme)

    # F7.6 许可证：Apache-2.0 全文 + 模块元数据一致
    lic = read("LICENSE")
    check("F7.6 LICENSE 为 Apache-2.0", "Apache License" in lic and "Version 2.0" in lic)
    mod = read("moon.mod")
    check("F7.6 moon.mod license=Apache-2.0", 'license = "Apache-2.0"' in mod)
    check(
        "F7.6 README 注明参考实现范围",
        "docutils" in readme and "rust-rst" in readme,
    )

    # F7.1 对拍资产
    fixtures = sorted((ROOT / "tests/fixtures").glob("*.rst"))
    check("F7.1 fixture 不少于 8 个", len(fixtures) >= 8, str(len(fixtures)))
    check("F7.1 允许差异清单存在", (ROOT / "tests/allowed-differences.md").exists())
    check("F7.1 对拍脚本存在", (ROOT / "tests/diff.py").exists())

    # F7.2 测试文件覆盖 F1–F6
    tests = "\n".join(
        p.read_text(encoding="utf-8") for p in (ROOT / "src/rst").glob("*_wbtest.mbt")
    )
    missing = []
    for chapter, count in {"F1": 5, "F2": 21, "F3": 10, "F4": 13, "F5": 7, "F6": 6}.items():
        for i in range(1, count + 1):
            tag = f"{chapter}.{i} "
            if tag not in tests:
                missing.append(f"{chapter}.{i}")
    check("F7.2 每个 F 编号至少有 1 个用例", not missing, ",".join(missing))

    print()
    if FAILS:
        print(f"失败 {len(FAILS)} 项")
        return 1
    print("工程项自检全部通过")
    return 0


if __name__ == "__main__":
    sys.exit(main())