#!/usr/bin/env python3
"""F7.1 差分对拍：docutils(html5) 与 rst-moonbit 的 HTML 片段逐 token 比对。

用法:
    python tests/diff.py                # 跑 tests/fixtures 全部用例
    python tests/diff.py 04-inline      # 只跑名字包含该子串的用例
    python tests/diff.py -v             # 输出首个差异的上下文

环境变量:
    PYTHON_DOCUTILS  指定装有 docutils 的解释器（默认当前解释器）
    MOON_CLI         CLI 调用前缀，默认 "moon run cmd/rst2html --target wasm-gc --"
"""

import html as html_mod
import re
import os
import subprocess
import sys
import time
from contextlib import contextmanager
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FIXTURES = ROOT / "tests" / "fixtures"

# 允许差异（见 tests/allowed-differences.md）：A3 数学内容在 HTML 中的等价形态转换。
# docutils 用 math_output=LaTeX 输出 TeX 原文（<tt class="math"> 与 <pre class="math ...">），
# 本项目输出 <span class="math"> 与 <div class="math ..."><pre class="math literal-block">；
# 这里把 docutils 侧规范化成本项目形态后再逐 token 比较，TeX 明文必须完全一致。
# A1/A9/A13 等已对齐项不再从两侧删除任何 id/class/内容；A2 在现有 fixture 上也已一致。
ALLOWED_STRIP = [
    (r'<tt class="math">(.*?)</tt>', r'<span class="math">\1</span>'),
    (
        r'<pre class="math([^"]*)">\n(.*?)\n</pre>',
        r'<div class="math\1 docutils container">\n<pre class="math literal-block">\2</pre>\n</div>',
    ),
]

# 需要跨行匹配的规则（数学块多行）
ALLOWED_STRIP_FLAGS = [re.S] * len(ALLOWED_STRIP)

# 不参与自动对拍的用例：错误路径。docutils 在 report_level=5 下不输出
# system-message 节点，而我们仍会产出诊断文本（见 allowed-differences.md 第 8 条），
# 结构必然不同。这些用例的正确性由 src/rst/fix_wbtest.mbt 的单元测试覆盖。
SKIP = {
    "15-date": "错误路径：docutils 在 report_level=5 下不输出 system-message",
    "19-roles-unknown": "错误路径：未注册角色，docutils 静默文本 / 本项目 problematic span",
}

# 项目扩展的独立校验：docutils 拒绝这些输入（或需要宿主注入），
# 由 compare_project_only 按项目预期断言。
PROJECT_ONLY = {
    "38-raw-url": "raw :url: 走宿主注入 fetcher；CLI 默认无网络读取，校验受控拒绝诊断",
    "39-contents-local-container": "docutils 禁止 compound 内 contents :local:；本项目按父链层级生成局部目录",
}

# 错误路径用例：docutils 在 report_level=2 输出 system-message（结构差异见 A4/A12，
# 因此不做 token 全等），但两侧必须都包含相同的诊断文本与恢复后的正文内容。
ERROR_FIXTURES = {
    "43-table-error": [
        "Before.",
        "Malformed table. Bottom border missing or corrupt.",
        "After.",
    ],
    "44-simple-table-error": [
        "Before.",
        "Malformed table. No bottom table border found.",
        "After.",
    ],
    "45-directive-error": [
        "Before.",
        'Unknown directive type "nosuch".',
        "keep me",
        "After.",
    ],
    "46-inline-error": [
        "Before.",
        'Unknown interpreted text role "unknownrole".',
        "text",
        "After.",
    ],
}

# 文档级内容（<header>/<footer>/文档标题/副标题）只在 standalone 输出，
# fragment 里根本没有，拿 fragment 比会得到"两边都是空壳"的无效 PASS。
STANDALONE_FIXTURES = {"13-header-footer", "14-title", "16-subtitle"}

# meta 指令只进 <head>，fragment 里被丢弃；这类用例对比 head 内的用户 meta
# （排除 docutils 固定输出与本项目的 charset）再加上文档级内容。
META_FIXTURES = {"30-meta"}

_META = dict(
    report_level=5,
    halt_level=6,
    output_encoding="unicode",
    # 固定关闭 pygments 语法高亮：本项目不实现高亮，而 docutils 是否高亮
    # 取决于当前 Python 有没有装 pygments，不固定会让对拍结果随环境漂移。
    syntax_highlight="none",
    # 数学输出固定为 LaTeX 原文，便于校验 TeX 内容本身（A3 只允许标签形态差异）。
    math_output="LaTeX",
)

FIXED_DATE = (2026, 12, 19, 0, 0, 0, 5, 353, 0)


@contextmanager
def fixed_clock():
    """B5：固定 docutils 的 strftime 时钟，与 CLI 的 MOONRST_TODAY 对齐。"""
    orig = time.strftime

    def _patched(fmt, t=None):
        return orig(fmt, FIXED_DATE if t is None else t)

    time.strftime = _patched
    try:
        yield
    finally:
        time.strftime = orig


def _publish_parts(src: str, source_path: Path = None, report_level=None):
    from docutils.core import publish_parts

    meta = dict(_META)
    if report_level is not None:
        meta["report_level"] = report_level
    return publish_parts(
        src,
        writer_name="html5",
        settings_overrides=meta,
        source_path=str(source_path) if source_path else None,
    )


def docutils_body(src: str, source_path: Path = None) -> str:
    parts = _publish_parts(src, source_path)
    # B8：docutils 的 html5 writer 把 docinfo 放在 parts["docinfo"]，
    # body 不含它；比较时按页面顺序把它拼回正文之前。
    return parts.get("docinfo", "") + parts["body"]


def docutils_standalone(src: str, source_path: Path = None) -> str:
    """docutils 侧拼出"文档级内容 + 正文"的顺序：header → 标题 → 副标题 → body → footer。"""
    parts = _publish_parts(src, source_path)
    return "".join(parts.get(k, "") for k in ("header", "html_title", "html_subtitle", "body", "footer"))


def docutils_error_body(src: str, source_path: Path = None) -> str:
    """错误路径用例：docutils 以 report_level=2 输出 system-message 与恢复内容。"""
    return _publish_parts(src, source_path, report_level=2)["body"]


def plain_text(fragment: str) -> str:
    """去标签、反转义并压缩空白，用于比较诊断文本与恢复内容。"""
    text = re.sub(r"<[^>]+>", " ", fragment)
    text = html_mod.unescape(text)
    return re.sub(r"\s+", " ", text).strip()


def docutils_user_meta(src: str, source_path: Path = None) -> str:
    """docutils 侧去掉固定输出（generator / viewport）后的 meta 标签，保持原顺序。"""
    parts = _publish_parts(src, source_path)
    lines = [
        line for line in parts.get("meta", "").splitlines()
        if 'name="generator"' not in line and 'name="viewport"' not in line
    ]
    return "".join(lines)


def moon_user_meta(html: str) -> str:
    """本项目 standalone <head> 内去掉 charset 后的 meta 标签。"""
    m = re.search(r"<head>(.*?)</head>", html, re.S)
    if not m:
        return ""
    lines = [
        line for line in m.group(1).splitlines()
        if line.startswith("<meta ") and 'charset="utf-8"' not in line
    ]
    return "".join(lines)


def _run_cli(path: Path, standalone: bool) -> str:
    cli = os.environ.get("MOON_CLI", "moon run cmd/rst2html --target wasm-gc --")
    cmd = cli.split() + [str(path)]
    if not standalone:
        cmd.append("--fragment")
    env = os.environ.copy()
    env.setdefault("MOONRST_TODAY", "2026-12-19")
    proc = subprocess.run(cmd, cwd=str(ROOT), capture_output=True, text=True,
                          encoding="utf-8", errors="replace", env=env)
    if proc.returncode != 0:
        lines = [ln for ln in proc.stderr.splitlines() if ln.startswith("Error")]
        raise RuntimeError("CLI 失败: " + ("\n".join(lines[:5]) or proc.stderr[-800:]))
    return proc.stdout


def moon_body(path: Path) -> str:
    return _run_cli(path, standalone=False)


def body_inner(html: str) -> str:
    """取 <body> 内文并去掉 <main> 包装（两侧的容器写法本来就不同）。"""
    m = re.search(r"<body[^>]*>(.*)</body>", html, re.S)
    inner = m.group(1) if m else html
    return re.sub(r"</?main[^>]*>\n?", "", inner)


def tokens(html: str):
    """拆成标签/文本 token 序列；<pre> 内文本原样保留，其余空白归一。"""
    out = []
    in_pre = 0
    for part in re.split(r"(<[^>]+>)", html):
        if not part:
            continue
        if part.startswith("<"):
            if part.startswith("<pre"):
                in_pre += 1
            elif part.startswith("</pre"):
                in_pre -= 1
            out.append(part)
        elif in_pre:
            out.append(part)
        else:
            text = re.sub(r"\s+", " ", part).strip()
            if text:
                out.append(text)
    return out


def strip_allowed(html: str) -> str:
    for (pat, repl), flag in zip(ALLOWED_STRIP, ALLOWED_STRIP_FLAGS):
        html = re.sub(pat, repl, html, flags=flag)
    return html


def compare_project_only(name: str) -> bool:
    path = FIXTURES / (name + ".rst")
    if name == "38-raw-url":
        html = _run_cli(path, standalone=False)
        if "cannot fetch URL" in html and "system-message" in html:
            return True
        print("FAIL 38-raw-url: 缺少受控拒绝诊断")
        return False
    if name == "39-contents-local-container":
        html = _run_cli(path, standalone=False)
        ok = (
            '<nav class="contents local"' in html
            and 'href="#alpha"' in html
            and 'href="#beta"' in html
            and 'href="#outside"' not in html
        )
        if ok:
            return True
        print("FAIL 39-contents-local-container: 局部目录未按父链层级生成")
        return False
    return False


def compare_error(name: str, verbose: bool) -> bool:
    path = FIXTURES / (name + ".rst")
    src = path.read_text(encoding="utf-8")
    needles = ERROR_FIXTURES[name]
    ref_html = docutils_error_body(src, path)
    got_html = moon_body(path)
    ref_text = plain_text(ref_html)
    got_text = plain_text(got_html)
    ref_raw = html_mod.unescape(ref_html)
    got_raw = html_mod.unescape(got_html)
    ok = True
    for needle in needles:
        if needle not in ref_text and needle not in ref_raw:
            print(f"FAIL {name}: docutils 基准缺少预期文本: {needle!r}")
            ok = False
        if needle not in got_text and needle not in got_raw:
            print(f"FAIL {name}: 本项目输出缺少预期文本: {needle!r}")
            ok = False
    if not ok and verbose:
        print("  docutils:", ref_text[:1200])
        print("  moonbit :", got_text[:1200])
    return ok


def compare(name: str, verbose: bool) -> bool:
    path = FIXTURES / (name + ".rst")
    src = path.read_text(encoding="utf-8")
    if name in PROJECT_ONLY:
        return compare_project_only(name)
    if name in ERROR_FIXTURES:
        return compare_error(name, verbose)
    # 先给 standalone 兜底：META_FIXTURES 分支不走下面 else 里的赋值，
    # 但失败信息里会读它，未初始化会抛 UnboundLocalError。
    standalone = name in STANDALONE_FIXTURES
    if name in META_FIXTURES:
        ref_html = docutils_user_meta(src, path) + docutils_standalone(src, path)
        full = _run_cli(path, standalone=True)
        got_html = moon_user_meta(full) + body_inner(full)
    else:
        if standalone:
            ref_html = docutils_standalone(src, path)
            got_html = body_inner(_run_cli(path, standalone=True))
        else:
            ref_html = docutils_body(src, path)
            got_html = moon_body(path)
    ref = tokens(strip_allowed(ref_html))
    got = tokens(strip_allowed(got_html))
    if ref == got:
        if name == "14-title":
            full = _run_cli(path, standalone=True)
            if "<title>My Doc Title</title>" not in full:
                print("FAIL 14-title: standalone <title> 未使用 .. title::")
                return False
        return True
    print(f"FAIL {name}{' (standalone)' if standalone else ''}")
    limit = min(len(ref), len(got))
    for i in range(limit):
        if ref[i] != got[i]:
            print(f"  首个差异 @ {i}")
            print(f"  docutils: {ref[i][:200]}")
            print(f"  moonbit : {got[i][:200]}")
            if verbose:
                lo = max(0, i - 5)
                print("  --- docutils 上下文 ---")
                print("  " + " ".join(ref[lo:i + 5])[:1500])
                print("  --- moonbit 上下文 ---")
                print("  " + " ".join(got[lo:i + 5])[:1500])
            break
    else:
        print(f"  token 数量不同: docutils={len(ref)} moonbit={len(got)}")
        tail = ref[limit:] or got[limit:]
        print("  多出部分: " + " ".join(tail)[:800])
    return False


def main() -> int:
    verbose = "-v" in sys.argv
    filters = [a for a in sys.argv[1:] if not a.startswith("-")]
    names = sorted(p.stem for p in FIXTURES.glob("*.rst"))
    if filters:
        names = [n for n in names if any(f in n for f in filters)]
    passed = failed = skipped = 0
    with fixed_clock():
        for name in names:
            if name in SKIP:
                print(f"SKIP {name}: {SKIP[name]}")
                skipped += 1
                continue
            try:
                ok = compare(name, verbose)
            except Exception as exc:  # noqa: BLE001
                print(f"ERROR {name}: {exc}")
                ok = False
            if ok:
                passed += 1
                tag = ""
                if name in PROJECT_ONLY:
                    tag = " (project-only)"
                elif name in ERROR_FIXTURES:
                    tag = " (error-path)"
                print(f"PASS {name}" + tag)
            else:
                failed += 1
    print(f"\n{passed} passed, {failed} failed, {skipped} skipped, {len(names)} total")
    return 0 if failed == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
