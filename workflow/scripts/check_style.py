#!/usr/bin/env python3
'''教程风格检查脚本：拦截类比词、非中文正文、未替换占位符与空章节。'''

import re
import sys
from pathlib import Path

ANALOGY_RE = re.compile(
    r"就像|好比|犹如|宛如|仿佛|如同|打个比方|打比方|比作|类似于|相当于|可以理解为|本质上就是一个"
)
PLACEHOLDER_RE = re.compile(r"\bTODO\b|\bFIXME\b|\bTBD\b|\[待补充\]|\[插入.*?\]")
CITATION_RE = re.compile(
    r"出处\s*[:：]"          # 出处：xxx
    r"|\(\s*出处"            # （出处 xxx
    r"|（\s*出处"
    r"|\|\s*出处\s*\|"       # 表格的「出处」列
    r"|第\s*\d+\s*(?:至|到|[-~])\s*\d+\s*行"   # 第 N 至 M 行
    r"|第\s*\d+\s*行"                          # 第 N 行
)
INLINE_CODE_RE = re.compile(r"`[^`]*`")
URL_RE = re.compile(r"https?://\S+")
MD_LINK_URL_RE = re.compile(r"\]\([^)]+\)")
CJK_RE = re.compile(r"[\u4e00-\u9fff]")
ENG_WORD_RE = re.compile(r"\b[A-Za-z]{3,}\b")


def check_file(path: Path) -> list[str]:
    issues: list[str] = []
    text = path.read_text(encoding="utf-8")
    if len(text.strip()) < 100:
        issues.append(f"{path}: 文件内容过短（少于 100 字符），疑似空章节或草稿。")

    in_code_block = False
    prose_lines: list[str] = []
    for idx, line in enumerate(text.splitlines(), start=1):
        stripped = line.strip()
        if stripped.startswith("```"):
            in_code_block = not in_code_block
            continue
        if in_code_block:
            continue
        m_a = ANALOGY_RE.search(line)
        if m_a:
            issues.append(f"{path}:{idx}: 命中禁用类比表达「{m_a.group(0)}」 -> {stripped[:80]}")
        m_p = PLACEHOLDER_RE.search(line)
        if m_p:
            issues.append(f"{path}:{idx}: 命中未完成占位符「{m_p.group(0)}」 -> {stripped[:80]}")
        m_c = CITATION_RE.search(line)
        if m_c:
            issues.append(f"{path}:{idx}: 命中出处括注或行号定位「{m_c.group(0)}」，教程正文禁止出现 -> {stripped[:80]}")
        cleaned = URL_RE.sub("", MD_LINK_URL_RE.sub("]", INLINE_CODE_RE.sub("", line)))
        prose_lines.append(cleaned)

    prose = "\n".join(prose_lines)
    cjk = len(CJK_RE.findall(prose))
    eng = len(ENG_WORD_RE.findall(prose))
    if cjk < 30:
        issues.append(f"{path}: 中文字符数过少（仅 {cjk} 字），所有教程文档必须使用简体中文。")
    elif (cjk + eng) > 0 and (cjk / (cjk + eng)) < 0.45:
        issues.append(f"{path}: 非代码正文中文占比偏低（中文 {cjk} 字 vs 英文词 {eng} 个），疑似存在大段未翻译英文。")
    return issues


def main() -> int:
    if len(sys.argv) < 2:
        print("Usage: check_style.py <file_or_dir> [...]", file=sys.stderr)
        return 2
    targets: list[Path] = []
    for arg in sys.argv[1:]:
        p = Path(arg)
        if p.is_dir():
            for md in sorted(p.rglob("*.md")):
                if ".git" not in md.parts:
                    targets.append(md)
        elif p.is_file() and p.suffix == ".md":
            targets.append(p)
    all_issues = []
    for t in targets:
        all_issues.extend(check_file(t))
    if all_issues:
        print("STYLE CHECK FAILED:", file=sys.stderr)
        for item in all_issues:
            print(f"  - {item}", file=sys.stderr)
        return 1
    print(f"ALL PASSED ({len(targets)} markdown file(s) checked).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
