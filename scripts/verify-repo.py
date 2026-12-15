#!/usr/bin/env python3
"""ai-workflow 全仓库机械化校验脚本（零第三方依赖，适用于本地与 GitHub Actions CI）。"""

from __future__ import annotations

import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ERRORS: list[str] = []


def fail(msg: str) -> None:
    ERRORS.append(msg)
    print(f"[FAIL] {msg}")


def ok(msg: str) -> None:
    print(f"[OK]   {msg}")


def check_agents_and_claude() -> None:
    agents = ROOT / "templates" / "root" / "AGENTS.md"
    claude = ROOT / "templates" / "root" / "CLAUDE.md"
    if not agents.exists():
        fail("Missing templates/root/AGENTS.md")
    else:
        txt = agents.read_text(encoding="utf-8")
        lines = txt.splitlines()
        if len(lines) > 45:
            fail(f"AGENTS.md exceeds 45 lines ({len(lines)})")
        if re.search(r"[()（）]", txt):
            fail("AGENTS.md contains forbidden parentheses")
        else:
            ok(f"AGENTS.md ({len(lines)} lines, 0 parentheses)")

    if not claude.exists():
        fail("Missing templates/root/CLAUDE.md")
    else:
        lines = [ln.strip() for ln in claude.read_text(encoding="utf-8").splitlines()]
        if "@AGENTS.md" not in lines:
            fail("CLAUDE.md missing bare '@AGENTS.md' line")
        else:
            ok("CLAUDE.md bare @AGENTS.md verified")


def check_skills() -> None:
    skills_dir = ROOT / "skills"
    skill_files = sorted(skills_dir.glob("*/SKILL.md"))
    if not skill_files:
        fail("No skills/*/SKILL.md found")
        return
    for sf in skill_files:
        txt = sf.read_text(encoding="utf-8")
        if not txt.startswith("---"):
            fail(f"{sf.relative_to(ROOT)} missing YAML frontmatter")
            continue
        m = re.match(r"^---\r?\n(.*?)\r?\n---", txt, re.S)
        if not m or "name:" not in m.group(1) or "description:" not in m.group(1):
            fail(f"{sf.relative_to(ROOT)} frontmatter missing name or description")
        else:
            ok(f"Skill valid: {sf.relative_to(ROOT)}")


def check_utf8_and_privacy() -> None:
    banned_patterns = [
        (r"[A-Za-z]:[\\/]+(?:Users|Documents and Settings)[\\/]+[^\\/\s<>|?*]+", "Hardcoded Windows user path"),
        (r"/(?:Users|home)/[^/\s<>|?*]+", "Hardcoded POSIX user path"),
        (r"ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|sk-[A-Za-z0-9]{20,}", "Potential leaked API token"),
    ]
    text_exts = {".md", ".ps1", ".sh", ".py", ".yml", ".yaml", ".html", ".svg", ".json"}
    checked = 0
    for p in ROOT.rglob("*"):
        if ".git" in p.parts or not p.is_file() or p.suffix.lower() not in text_exts:
            continue
        if p.resolve() == Path(__file__).resolve():
            continue
        try:
            txt = p.read_text(encoding="utf-8")
        except UnicodeDecodeError:
            fail(f"Non-UTF8 file: {p.relative_to(ROOT)}")
            continue
        if "\ufffd" in txt:
            fail(f"Garbled replacement char in {p.relative_to(ROOT)}")
        for pat, label in banned_patterns:
            if re.search(pat, txt):
                fail(f"{label} in {p.relative_to(ROOT)}")
        checked += 1
    ok(f"UTF-8 & privacy scan passed across {checked} text files")


def check_assets_and_readme_links() -> None:
    readme = ROOT / "README.md"
    txt = readme.read_text(encoding="utf-8")
    refs = re.findall(r'(?:src|srcset)="([^"]+)"', txt)
    refs += re.findall(r'\]\(((?:\./)?[A-Za-z0-9_./-]+\.(?:md|png|svg|ps1|sh|html|yml))\)', txt)
    checked = 0
    for ref in refs:
        if ref.startswith(("http://", "https://", "#")):
            continue
        clean = ref.split("?")[0].split("#")[0]
        target = (ROOT / clean).resolve()
        if not target.exists():
            fail(f"Broken README reference: {ref}")
        checked += 1
    ok(f"README local assets & doc links verified ({checked} refs)")

    svg_count = 0
    for svg in (ROOT / "assets").glob("*.svg"):
        try:
            ET.fromstring(svg.read_text(encoding="utf-8"))
            svg_count += 1
        except ET.ParseError as exc:
            fail(f"Invalid SVG {svg.name}: {exc}")
    ok(f"SVG XML syntax verified ({svg_count} files)")


def main() -> None:
    check_agents_and_claude()
    check_skills()
    check_utf8_and_privacy()
    check_assets_and_readme_links()
    if ERRORS:
        print(f"\nVerification failed with {len(ERRORS)} error(s).")
        sys.exit(1)
    print("\nAll ai-workflow repository checks passed.")


if __name__ == "__main__":
    main()
