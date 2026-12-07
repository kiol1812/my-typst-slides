#!/usr/bin/env python3
"""Pair each slide page with its speaker script -> out/<slide>-handout.pdf.

The script lives at slides/<slide>/script.md (git-ignored). Every `##` / `###`
heading that ends with a time in parentheses, e.g. `## 3. Method（2:30）`, is one
PDF page, in page order; everything else is ignored. See guides/script.md.

Usage: python3 scripts/handout.py <slide>   (expects out/<slide>.pdf, see `just handout`)
"""
import json
import pathlib
import re
import shutil
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
FLAGS = ["--root", ".", "--package-path", "packages", "--font-path", "fonts"]
PAGE = re.compile(r"^#{2,3} (.+?[（(][^（()）]*?(\d+):(\d{2})[）)])\s*$")
HEADING = re.compile(r"^#{1,6} ")
BULLET = re.compile(r"^[-*] ")
INLINE = re.compile(r"\*\*(.+?)\*\*|`([^`]+)`")
HINT = re.compile(r"^([（(][^）)]*[）)])")
CJK = re.compile(r"[⺀-鿿＀-￯]")


def spans(text):
    """Inline markdown -> [kind, text] pairs: text / strong / code / hint."""
    out = []
    m = HINT.match(text)
    if m:
        out.append(["hint", m.group(1)])
        text = text[m.end():]
    pos = 0
    for m in INLINE.finditer(text):
        if m.start() > pos:
            out.append(["text", text[pos:m.start()]])
        out.append(["strong", m.group(1)] if m.group(1) else ["code", m.group(2)])
        pos = m.end()
    if pos < len(text):
        out.append(["text", text[pos:]])
    return out


def join(a, b):
    """Join wrapped lines; no space between CJK characters."""
    if not a:
        return b
    sep = "" if CJK.match(a[-1]) or CJK.match(b[0]) else " "
    return a + sep + b


def blocks(lines):
    """Paragraphs, bullet lists and transition cues for one page."""
    out, para, items = [], "", []

    def flush_para():
        nonlocal para
        if para:
            kind = "cue" if para.startswith("轉場") else "para"
            out.append({"kind": kind, "spans": spans(para)})
            para = ""

    def flush_list():
        if items:
            out.append({"kind": "list", "items": [spans(i) for i in items]})
            items.clear()

    for raw in lines:
        line = raw.strip()
        if not line or line == "---" or HEADING.match(line):
            flush_para()
            flush_list()
        elif BULLET.match(line):
            flush_para()
            items.append(line[2:])
        elif items and raw.startswith((" ", "\t")):
            items[-1] = join(items[-1], line)
        else:
            flush_list()
            para = join(para, line)
    flush_para()
    flush_list()
    return out


def sections(md):
    """[(title, seconds, lines)] for every page heading, in order."""
    out = []
    for line in md.splitlines():
        m = PAGE.match(line)
        if m:
            out.append((m.group(1), int(m.group(2)) * 60 + int(m.group(3)), []))
        elif HEADING.match(line):
            out.append(None)
        elif out and out[-1] is not None:
            out[-1][2].append(line)
    return [s for s in out if s is not None]


def page_count(pdf):
    if not shutil.which("pdfinfo"):
        sys.exit("✗ 需要 pdfinfo（sudo pacman -S poppler）")
    info = subprocess.run(["pdfinfo", str(pdf)], capture_output=True, text=True, check=True).stdout
    return int(re.search(r"^Pages:\s+(\d+)", info, re.M).group(1))


def clock(sec):
    return f"{sec // 60}:{sec % 60:02d}"


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    slide = sys.argv[1]
    script = ROOT / "slides" / slide / "script.md"
    pdf = ROOT / "out" / f"{slide}.pdf"
    if not script.is_file():
        sys.exit(f"✗ 找不到 {script.relative_to(ROOT)}（格式見 guides/script.md）")
    if not pdf.is_file():
        sys.exit(f"✗ 找不到 out/{slide}.pdf，請先 just build {slide}")

    secs = sections(script.read_text())
    pages = page_count(pdf)
    if len(secs) != pages:
        print(f"✗ 講稿有 {len(secs)} 段，簡報有 {pages} 頁；講稿段落依序對應：", file=sys.stderr)
        for i in range(max(len(secs), pages)):
            title = secs[i][0] if i < len(secs) else "（缺）"
            mark = "" if i < pages else "  <- 超出簡報頁數"
            print(f"  p.{i + 1:>3}  {title}{mark}", file=sys.stderr)
        sys.exit(1)

    data = {
        "slide": slide,
        "pages": [{"title": t, "blocks": blocks(lines)} for t, _, lines in secs],
    }
    (ROOT / "out" / f"{slide}-handout.json").write_text(json.dumps(data, ensure_ascii=False))
    out = f"out/{slide}-handout.pdf"
    typst = ["typst", "compile", *FLAGS, "--input", f"slide={slide}", "scripts/handout.typ", out]
    subprocess.run(typst, cwd=ROOT, check=True)

    query = ["typst", "query", *FLAGS, "--input", f"slide={slide}", "scripts/handout.typ",
             "<handout-overflow>", "--field", "value"]
    tight = json.loads(subprocess.run(query, cwd=ROOT, capture_output=True, text=True, check=True).stdout)
    total = sum(s for _, s, _ in secs)
    print(f"✓ {out}（{pages} 頁，講稿標示時間合計 {clock(total)}）")
    if tight:
        print(f"  以下頁面的講稿縮到最小字級仍放不下，請精簡：p. {', '.join(map(str, tight))}", file=sys.stderr)


if __name__ == "__main__":
    main()
