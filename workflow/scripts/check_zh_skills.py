#!/usr/bin/env python3
'''中文版技能仓校验脚本：检查 SKILL.md frontmatter、name 一致性、JSON 合法性、全中文与禁类比。'''

import argparse
import json
import re
import sys
from pathlib import Path

ANALOGY_RE = re.compile(
    r"就像|好比|犹如|宛如|仿佛|如同|打个比方|打比方|比作|类似于|相当于|可以理解为|本质上就是一个"
)
PLACEHOLDER_RE = re.compile(r"\bTODO\b|\bFIXME\b|\bTBD\b|\[待补充\]")
INLINE_CODE_RE = re.compile(r"`[^`]*`")
URL_RE = re.compile(r"https?://\S+")
MD_LINK_URL_RE = re.compile(r"\]\([^)]+\)")
CJK_RE = re.compile(r"[\u4e00-\u9fff]")
ENG_WORD_RE = re.compile(r"\b[A-Za-z]{3,}\b")


def extract_frontmatter(text: str) -> tuple[str | None, str]:
    lines = text.splitlines()
    if not lines or lines[0].strip() != "---":
        return None, text
    for i in range(1, len(lines)):
        if lines[i].strip() == "---":
            return "\n".join(lines[1:i]), "\n".join(lines[i + 1 :])
    return None, text


def check_markdown(path: Path, upstream_root: Path | None, zh_root: Path) -> list[str]:
    issues: list[str] = []
    text = path.read_text(encoding="utf-8")
    fm, body = extract_frontmatter(text)

    if path.name == "SKILL.md":
        if fm is None:
            issues.append(f"{path}: SKILL.md 缺少合法的 YAML frontmatter（必须以 --- 包裹）。")
        else:
            name_m = re.search(r"^name:\s*(.+)$", fm, re.MULTILINE)
            desc_m = re.search(r"^description:\s*(.+)$", fm, re.MULTILINE)
            if not name_m:
                issues.append(f"{path}: frontmatter 缺少 name 字段。")
            if not desc_m:
                issues.append(f"{path}: frontmatter 缺少 description 字段。")
            elif not CJK_RE.search(desc_m.group(1)):
                issues.append(f"{path}: frontmatter 的 description 尚未翻译为中文。")

            if upstream_root is not None:
                rel = path.relative_to(zh_root)
                src_file = upstream_root / rel
                if src_file.exists():
                    src_fm, _ = extract_frontmatter(src_file.read_text(encoding="utf-8"))
                    if src_fm and name_m:
                        src_name = re.search(r"^name:\s*(.+)$", src_fm, re.MULTILINE)
                        if src_name and src_name.group(1).strip() != name_m.group(1).strip():
                            issues.append(
                                f"{path}: frontmatter name ({name_m.group(1).strip()}) 与上游 ({src_name.group(1).strip()}) 不一致。"
                            )

    in_code = False
    prose_lines = []
    for idx, line in enumerate(body.splitlines(), start=1):
        stripped = line.strip()
        if stripped.startswith("```"):
            in_code = not in_code
            continue
        if in_code:
            continue
        m_a = ANALOGY_RE.search(line)
        if m_a:
            issues.append(f"{path}:{idx}: 命中禁用类比词「{m_a.group(0)}」 -> {stripped[:80]}")
        m_p = PLACEHOLDER_RE.search(line)
        if m_p:
            issues.append(f"{path}:{idx}: 命中占位符「{m_p.group(0)}」 -> {stripped[:80]}")
        cleaned = URL_RE.sub("", MD_LINK_URL_RE.sub("]", INLINE_CODE_RE.sub("", line)))
        prose_lines.append(cleaned)

    prose = "\n".join(prose_lines)
    cjk = len(CJK_RE.findall(prose))
    eng = len(ENG_WORD_RE.findall(prose))
    if len(prose.strip()) > 60 and cjk < 10:
        issues.append(f"{path}: 正文几乎不含中文（仅 {cjk} 字），疑似尚未翻译。")
    elif (cjk + eng) > 40 and (cjk / (cjk + eng)) < 0.35:
        issues.append(f"{path}: 非代码正文中文占比偏低（中文 {cjk} 字 vs 英文词 {eng} 个），请检查是否遗漏翻译。")
    return issues


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--config", default="workflow/config.json")
    parser.add_argument("--file", default="", help="仅检查单个文件")
    args = parser.parse_args()

    root = Path.cwd()
    cfg = json.loads((root / args.config).read_text(encoding="utf-8"))
    zh_root = (root / cfg["zh_skills"]["path"]).resolve()
    up_root = (root / cfg["upstream"]["path"]).resolve()
    if not up_root.exists():
        up_root = None

    issues: list[str] = []
    checked = 0

    if args.file:
        target = Path(args.file).resolve()
        if target.suffix.lower() in {".md", ".mdx"}:
            issues.extend(check_markdown(target, up_root, zh_root))
            checked = 1
        elif target.suffix.lower() == ".json":
            try:
                json.loads(target.read_text(encoding="utf-8"))
            except Exception as e:
                issues.append(f"{target}: JSON 语法错误: {e}")
            checked = 1
    else:
        if not zh_root.exists():
            print(f"ERROR: 中文版产出子仓目录不存在: {zh_root}", file=sys.stderr)
            return 2
        for p in sorted(zh_root.rglob("*")):
            if ".git" in p.parts or "node_modules" in p.parts or not p.is_file():
                continue
            if p.suffix.lower() in {".md", ".mdx"}:
                issues.extend(check_markdown(p, up_root, zh_root))
                checked += 1
            elif p.suffix.lower() == ".json":
                try:
                    json.loads(p.read_text(encoding="utf-8"))
                except Exception as e:
                    issues.append(f"{p}: JSON 语法错误: {e}")
                checked += 1

    if issues:
        print("ZH SKILLS CHECK FAILED:", file=sys.stderr)
        for it in issues:
            print(f"  - {it}", file=sys.stderr)
        return 1

    print(f"ALL PASSED ({checked} file(s) checked in {zh_root.name}).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
