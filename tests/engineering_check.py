#!/usr/bin/env python3
"""F7.3–F7.6 工程项自检：示例实跑与输出校验、CI 配置、README、许可证、元数据、对拍登记。

用法：python tests/engineering_check.py

0.3.3 起从「文本存在性检查」升级为「真正运行示例并校验产物」：
示例在系统临时目录下生成输出，不污染仓库；每条命令都断言退出码、产物文件、
关键 HTML 片段与脚本自身的报告行。
"""

import importlib.util
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FAILS = []
MOON = os.environ.get("MOON_BIN") or shutil.which("moon")
SH = os.environ.get("SH_BIN") or shutil.which("sh") or shutil.which("bash")
TARGET = os.environ.get("MOON_TARGET", "wasm-gc")


def check(name, cond, detail=""):
    if cond:
        print(f"PASS {name}")
    else:
        print(f"FAIL {name}" + (f" :: {detail}" if detail else ""))
        FAILS.append(name)


def read(rel):
    p = ROOT / rel
    return p.read_text(encoding="utf-8") if p.exists() else ""


def tail(proc, limit=500):
    text = ((proc.stderr or "") + (proc.stdout or "")).strip()
    return text[-limit:] if text else "(无输出)"


def run(cmd, timeout=900):
    env = os.environ.copy()
    env.setdefault("MOONRST_TODAY", "2026-12-19")
    if MOON:
        env["PATH"] = str(Path(MOON).parent) + os.pathsep + env.get("PATH", "")
    return subprocess.run(
        cmd, cwd=str(ROOT), capture_output=True, text=True,
        encoding="utf-8", errors="replace", env=env, timeout=timeout,
    )


def run_ok(label, cmd):
    proc = run(cmd)
    check(f"F7.3 {label} 退出码 0", proc.returncode == 0, tail(proc))
    return proc


def check_out(label, path, must=(), must_not=()):
    path = Path(path)
    if not path.exists() or path.stat().st_size == 0:
        check(f"F7.3 {label} 产物存在且非空", False, str(path))
        return
    check(f"F7.3 {label} 产物存在且非空", True)
    text = path.read_text(encoding="utf-8", errors="replace")
    for needle in must:
        check(f"F7.3 {label} 含 {needle!r}", needle in text)
    for needle in must_not:
        check(f"F7.3 {label} 不含 {needle!r}", needle not in text)


def check_examples(tmp):
    """在临时目录实跑示例，校验退出码、产物内容与脚本报告行。"""
    check("F7.3 找到 moon 可执行文件", bool(MOON), "PATH 里没有 moon，可设 MOON_BIN")
    check("F7.3 找到 sh 可执行文件", bool(SH), "PATH 里没有 sh/bash，可设 SH_BIN")
    if not (MOON and SH):
        return

    single = tmp / "single"
    proc = run_ok("single.sh 单文件转换", [
        SH, "examples/single.sh", "examples/samples/hello.rst", str(single / "hello.html"),
    ])
    check("F7.3 single.sh 报告 OK", "OK:" in proc.stdout, tail(proc))
    check_out("single.sh", single / "hello.html",
              must=["<!DOCTYPE html>", "<section id=", "A minimal sample"])

    batch = tmp / "batch"
    proc = run_ok("batch.sh 目录批量", [
        SH, "examples/batch.sh", "examples/samples", str(batch),
    ])
    check("F7.3 batch.sh 报告 2 个文件失败 0", "共 2 个文件，失败 0 个" in proc.stdout, tail(proc))
    check_out("batch.sh hello", batch / "hello.html", must=["<!DOCTYPE html>", "<p>"])
    check_out("batch.sh nested/tables", batch / "nested" / "tables.html",
              must=["<!DOCTYPE html>", "<table"])

    frag = tmp / "fragment"
    proc = run_ok("batch_fragment.sh 片段批量", [
        SH, "examples/batch_fragment.sh", "examples/samples", str(frag),
    ])
    check("F7.3 batch_fragment.sh 报告 2 个文件失败 0",
          "共 2 个文件，失败 0 个" in proc.stdout, tail(proc))
    check_out("batch_fragment.sh hello", frag / "hello.html",
              must=["<section", "<ul class=\"simple\">"], must_not=["<!DOCTYPE html>"])
    check_out("batch_fragment.sh nested/tables", frag / "nested" / "tables.html",
              must=["<table"], must_not=["<!DOCTYPE html>"])

    s1 = tmp / "scenario_1"
    proc = run_ok("scenario_1 静态文档站", [
        SH, "examples/scenario_1/run.sh", "examples/samples", str(s1),
    ])
    check("F7.3 scenario_1 报告 2 个片段失败 0",
          "scenario_1: 2 fragment(s) generated, failed 0" in proc.stdout, tail(proc))
    check_out("scenario_1 hello", s1 / "hello.html",
              must=["<section"], must_not=["<!DOCTYPE html>"])

    s2 = tmp / "scenario_2"
    proc = run_ok("scenario_2 流水线批量", [
        SH, "examples/scenario_2/run.sh", str(s2),
    ])
    check("F7.3 scenario_2 报告 batch OK", "scenario_2: batch OK" in proc.stdout, tail(proc))
    read_exit = re.search(r"read failure exit=(-?\d+)", proc.stdout)
    write_exit = re.search(r"write failure exit=(-?\d+)", proc.stdout)
    check("F7.3 scenario_2 读失败非零退出",
          bool(read_exit) and int(read_exit.group(1)) != 0, tail(proc))
    check("F7.3 scenario_2 写失败非零退出",
          bool(write_exit) and int(write_exit.group(1)) != 0, tail(proc))
    check_out("scenario_2 hello-single", s2 / "hello-single.html",
              must=["<!DOCTYPE html>", "A minimal sample"])

    proc = run_ok("scenario_3 应用内渲染", [SH, "examples/scenario_3/run.sh"])
    for line in [
        "PASS: standalone=false returned a body-only HTML5 fragment",
        "PASS: valid document has 0 diagnostics",
        "PASS: parse() exposes diagnostics and render_document() renders them",
    ]:
        check(f"F7.3 scenario_3 输出 {line!r}", line in proc.stdout, tail(proc))

    proc = run_ok("diagnostics 诊断样例", [MOON, "run", "examples/diagnostics"])
    for line in [
        "Document.messages: 3",
        "system-message nodes in body: 3",
        "body contains <table>: false",
    ]:
        check(f"F7.3 diagnostics 输出 {line!r}", line in proc.stdout, tail(proc))

    proc = run_ok("fragment_api 库 API 样例",
                  [MOON, "run", "examples/fragment_api", "--target", TARGET])
    for line in [
        "<em>emphasis</em> and <strong>strong</strong>.",
        "fragment is body-only: true",
        "standalone starts with <!DOCTYPE html>: true",
    ]:
        check(f"F7.3 fragment_api 输出 {line!r}", line in proc.stdout, tail(proc))


def check_static():
    """F7.3–F7.6 静态项：示例文件、CI 步骤、README 小节、许可证与元数据。"""
    for rel in [
        "examples/single.ps1",
        "examples/batch.ps1",
        "examples/single.sh",
        "examples/batch.sh",
        "examples/batch_fragment.sh",
        "examples/samples/hello.rst",
        "examples/scenario_1/run.sh",
        "examples/scenario_2/run.sh",
        "examples/scenario_3/run.sh",
    ]:
        check(f"F7.3 示例存在 {rel}", (ROOT / rel).exists())

    ci = read(".github/workflows/ci.yml")
    for needle in [
        "moon fmt --check",
        "moon check --deny-warn",
        "moon test",
        "moon build --target native",
        "python tests/cli_test.py",
        "python tests/engineering_check.py",
        "python tests/diff.py",
    ]:
        check(f"F7.4 CI 含 {needle}", needle in ci)
    for needle in [
        "moon version --all | tee moon-version.txt",
        "actions/upload-artifact@v4",
        "name: assert moonc >= 1.0.0-rc3",
    ]:
        check(f"F7.4 CI 含 {needle}", needle in ci)
    check("F7.4 CI 上传 moon-version.txt", "path: moon-version.txt" in ci)

    try:
        import yaml  # noqa: PLC0415

        jobs = yaml.safe_load(ci)["jobs"]
        check("F7.4 CI job 为 wasm-gc/native/docutils",
              sorted(jobs) == ["docutils", "native", "wasm-gc"], str(sorted(jobs)))
        steps = jobs["wasm-gc"]["steps"]
        uses = [s.get("uses", "") for s in steps]
        check("F7.4 wasm-gc 上传 artifact",
              any(u.startswith("actions/upload-artifact@") for u in uses), str(uses))
    except ImportError:
        print("SKIP F7.4 YAML 结构校验：环境没有 pyyaml（正文关键行已按文本断言）")
    except (KeyError, TypeError) as exc:
        check("F7.4 CI YAML 结构可解析", False, repr(exc))

    readme = read("README.md")
    for key in ["目标", "安装", "用法", "示例", "已知不支持"]:
        check(f"F7.5 README 含「{key}」", key in readme)
    for key in ["unicode", "moonc", "fixture"]:
        check(f"F7.5 README 覆盖「{key}」", key in readme)
    check("F7.5 README 链接功能审计表", "docs/feature-audit.md" in readme)

    lic = read("LICENSE")
    check("F7.6 LICENSE 为 Apache-2.0", "Apache License" in lic and "Version 2.0" in lic)
    mod = read("moon.mod")
    check("F7.6 moon.mod license=Apache-2.0", 'license = "Apache-2.0"' in mod)
    check("F7.6 README 注明参考实现范围",
          "docutils" in readme and "rust-rst" in readme)
    ver = re.search(r'version = "([^"]+)"', mod)
    check("F7.6 moon.mod 有 version", bool(ver))
    if ver:
        check(f"F7.6 CHANGELOG 有 {ver.group(1)} 节",
              re.search(rf"^## {re.escape(ver.group(1))}\b", read("CHANGELOG.md"), re.M) is not None)
        check(f"F7.6 README 安装示例用 {ver.group(1)}",
              f"moon add Xcsa-ee/moonrst@{ver.group(1)}" in readme)

    check("F7.5 README 给出 docutils 0.23.1 安装命令",
          "python -m pip install docutils==0.23.1" in readme)
    check("F7.5 README 注明 Python 版本", "Python 3.12" in readme and "3.14.6" in readme)


def check_current_numbers():
    """2026-12-31 收尾：版本 / 单测数 / fixture 数与当前口径文档一致性、历史过期数字扫描。"""
    docs = {
        "README.md": read("README.md"),
        "docs/status-2026-12-31.md": read("docs/status-2026-12-31.md"),
        "docs/feature-audit.md": read("docs/feature-audit.md"),
        "tests/allowed-differences.md": read("tests/allowed-differences.md"),
        "docs/DESIGN.md": read("docs/DESIGN.md"),
    }
    check("F7.5 当前状态文档存在 docs/status-2026-12-31.md",
          bool(docs["docs/status-2026-12-31.md"]))
    check("F7.5 本地验证输出 docs/verify-2026-12-31.txt 存在",
          (ROOT / "docs/verify-2026-12-31.txt").exists())

    mod = read("moon.mod")
    ver = re.search(r'version = "([^"]+)"', mod)
    version = ver.group(1) if ver else ""
    tests_count = 0
    for pattern in ("src/**/*_wbtest.mbt", "cmd/**/*_wbtest.mbt"):
        for path in ROOT.glob(pattern):
            tests_count += len(re.findall(r'(?m)^test\s+"', path.read_text(encoding="utf-8")))
    fixtures_count = len(list((ROOT / "tests/fixtures").glob("*.rst")))
    check("F7.6 单测数静态计数为 184", tests_count == 184, str(tests_count))
    check("F7.6 fixture 数为 46", fixtures_count == 46, str(fixtures_count))

    for name, text in docs.items():
        check(f"F7.6 {name} 记录单测数 {tests_count}",
              re.search(rf"(?<!\d){tests_count}(?!\d)", text) is not None)
        check(f"F7.6 {name} 记录 fixture 数 {fixtures_count}",
              re.search(rf"(?<!\d){fixtures_count}\s*个", text) is not None)
    for name in ["README.md", "docs/status-2026-12-31.md", "docs/feature-audit.md", "tests/allowed-differences.md"]:
        check(f"F7.6 {name} 记录当前版本 {version}", bool(version) and version in docs[name])

    stale_tokens = ["154/154", "150/150", "现有 39", "39 个 fixture", "双 job"]
    for name in ["README.md", "docs/status-2026-12-31.md", "tests/allowed-differences.md", "docs/DESIGN.md"]:
        hits = [token for token in stale_tokens if token in docs[name]]
        check(f"F7.6 {name} 无历史过期数字", not hits, ",".join(hits))
    status = docs["docs/status-2026-12-31.md"]
    check("F7.6 status 文档列出三 job",
          all(k in status for k in ("wasm-gc", "native", "docutils")))


def load_diff_harness():
    spec = importlib.util.spec_from_file_location("moonrst_diff", ROOT / "tests/diff.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def check_fixtures():
    """F7.1 对拍资产：fixture 数量、diff.py 的分类表与实际文件一致、ALLOWED_STRIP 仅 A3。"""
    fixtures = sorted((ROOT / "tests/fixtures").glob("*.rst"))
    names = {p.stem for p in fixtures}
    check("F7.1 fixture 不少于 46 个", len(fixtures) >= 46, str(len(fixtures)))
    check("F7.1 允许差异清单存在", (ROOT / "tests/allowed-differences.md").exists())
    check("F7.1 对拍脚本存在", (ROOT / "tests/diff.py").exists())

    allowed = read("tests/allowed-differences.md")
    check("F7.1 差异清单登记 A3 数学转换", "A3" in allowed)
    check("F7.1 差异清单记录 fixture 数量",
          f"{len(fixtures)} 个" in allowed, f"期望文本含 {len(fixtures)} 个")

    harness = load_diff_harness()
    groups = {
        "SKIP": set(harness.SKIP),
        "PROJECT_ONLY": set(harness.PROJECT_ONLY),
        "ERROR_FIXTURES": set(harness.ERROR_FIXTURES),
        "STANDALONE_FIXTURES": set(harness.STANDALONE_FIXTURES),
        "META_FIXTURES": set(harness.META_FIXTURES),
    }
    for label, group in groups.items():
        stale = sorted(group - names)
        check(f"F7.1 {label} 登记项都有对应 fixture", not stale, ",".join(stale))
    labels = list(groups)
    for i, first in enumerate(labels):
        for second in labels[i + 1:]:
            overlap = sorted(groups[first] & groups[second])
            check(f"F7.1 {first} 与 {second} 不重叠", not overlap, ",".join(overlap))

    strip = harness.ALLOWED_STRIP
    check("F7.1 ALLOWED_STRIP 仅两条 A3 数学规则", len(strip) == 2, str(len(strip)))
    check("F7.1 ALLOWED_STRIP 覆盖 tt/span.math",
          any('tt class="math"' in pat for pat, _ in strip))
    check("F7.1 ALLOWED_STRIP 覆盖 pre/div.math",
          any('pre class="math' in pat for pat, _ in strip))

    readme = read("README.md")
    check("F7.1 README 记录的 fixture 数与仓库一致",
          f"{len(fixtures)} 个对拍" in readme, f"期望 README 含 {len(fixtures)} 个对拍")


def check_docs():
    audit = read("docs/feature-audit.md")
    check("F7.5 功能审计表存在", bool(audit))
    check("F7.5 审计表对应申报书核心功能", "拟实现的核心功能" in audit)
    for key in ["docs/DESIGN.md", "docs/publish-evidence.md", "docs/demo-script.md"]:
        check(f"F7.5 文档存在 {key}", (ROOT / key).exists())


LOCAL_PATH = re.compile(r"(Users[\\/][A-Za-z0-9_.-]+)|(/home/[a-z0-9_]+/)")
SCANNED = {".mbt", ".md", ".py", ".mod", ".yml", ".sh"}
SKIP_DIRS = {"_build", ".git", ".mooncakes"}


def check_no_local_paths():
    hits = []
    for path in ROOT.rglob("*"):
        if not path.is_file() or path.suffix not in SCANNED:
            continue
        if SKIP_DIRS & set(path.relative_to(ROOT).parts):
            continue
        try:
            text = path.read_text(encoding="utf-8")
        except (UnicodeDecodeError, OSError):
            continue
        for lineno, line in enumerate(text.splitlines(), 1):
            if LOCAL_PATH.search(line):
                hits.append(f"{path.relative_to(ROOT)}:{lineno}")
    check("F7.4 仓库内无本机绝对路径", not hits, " ".join(hits[:8]))


def main() -> int:
    with tempfile.TemporaryDirectory(prefix="moonrst-eng-") as tmp:
        check_examples(Path(tmp))
    check_static()
    check_current_numbers()
    check_fixtures()
    check_docs()
    check_no_local_paths()

    print()
    if FAILS:
        print(f"失败 {len(FAILS)} 项")
        return 1
    print("工程项自检全部通过")
    return 0


if __name__ == "__main__":
    sys.exit(main())
