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

import re
import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FIXTURES = ROOT / "tests" / "fixtures"

# 允许差异（见 tests/allowed-differences.md）：比较前在两侧同时抹掉
ALLOWED_STRIP = [
    (r' id="toc-entry-\d+"', ""),
    (r' id="footnote-reference-\d+"', ""),
    (r' id="citation-reference-\d+"', ""),
    (r' class="toc-backref"', ""),
    (r'<a [^>]*href="#toc-entry-\d+"[^>]*>(.*?)</a>', r"\1"),
    (r'<span class="sectnum">.*?</span>', ""),
    (r'<math[^>]*>.*?</math>', ""),
    (r'<span class="math">.*?</span>', ""),
]

# 需要跨行匹配的规则（MathML 多行）
ALLOWED_STRIP_FLAGS = [re.S] * len(ALLOWED_STRIP)


def docutils_body(src: str) -> str:
    from docutils.core import publish_parts

    parts = publish_parts(
        src,
        writer_name="html5",
        settings_overrides={
            "report_level": 5,
            "halt_level": 6,
            "output_encoding": "unicode",
            # 固定关闭 pygments 语法高亮：本项目不实现高亮，而 docutils 是否高亮
            # 取决于当前 Python 有没有装 pygments，不固定会让对拍结果随环境漂移。
            "syntax_highlight": "none",
        },
    )
    return parts["body"]


def moon_body(path: Path) -> str:
    cli = os.environ.get("MOON_CLI", "moon run cmd/rst2html --target wasm-gc --")
    cmd = cli.split() + [str(path), "--fragment"]
    proc = subprocess.run(cmd, cwd=str(ROOT), capture_output=True, text=True,
                          encoding="utf-8", errors="replace")
    if proc.returncode != 0:
        lines = [ln for ln in proc.stderr.splitlines() if ln.startswith("Error")]
        raise RuntimeError("CLI 失败: " + ("\n".join(lines[:5]) or proc.stderr[-800:]))
    return proc.stdout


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


def compare(name: str, verbose: bool) -> bool:
    path = FIXTURES / (name + ".rst")
    src = path.read_text(encoding="utf-8")
    ref = tokens(strip_allowed(docutils_body(src)))
    got = tokens(strip_allowed(moon_body(path)))
    if ref == got:
        return True
    print(f"FAIL {name}")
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
    passed = failed = 0
    for name in names:
        try:
            ok = compare(name, verbose)
        except Exception as exc:  # noqa: BLE001
            print(f"ERROR {name}: {exc}")
            ok = False
        if ok:
            passed += 1
            print(f"PASS {name}")
        else:
            failed += 1
    print(f"\n{passed} passed, {failed} failed, {len(names)} total")
    return 0 if failed == 0 else 1


if __name__ == "__main__":
    sys.exit(main())