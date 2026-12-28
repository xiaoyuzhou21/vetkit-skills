#!/usr/bin/env python3
"""Validate every skills/*/SKILL.md against the Agent Skills spec basics.

Checks: frontmatter present, name == directory (lowercase/hyphen, <=64),
description present and <=1024 chars, footer present, no pipe-to-shell
or recursive-delete instructions. Exit 0 clean, 1 findings, 2 usage.
"""
import pathlib, re, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
DANGEROUS = [r"curl[^\n]*\|\s*(sudo\s+)?(ba)?sh\b", r"wget[^\n]*\|\s*(ba)?sh\b",
             r"rm\s+-rf\s+[/~]", r"chmod\s+777"]


def main():
    skills = sorted((ROOT / "skills").glob("*/SKILL.md"))
    if not skills:
        print("no skills found", file=sys.stderr)
        return 2
    problems = []
    for path in skills:
        text = path.read_text(encoding="utf-8")
        name = path.parent.name
        m = re.match(r"^---\n(.*?)\n---\n", text, re.S)
        if not m:
            problems.append(f"{name}: missing frontmatter")
            continue
        fm = m.group(1)
        nm = re.search(r"^name:\s*(\S+)\s*$", fm, re.M)
        if not nm or nm.group(1) != name:
            problems.append(f"{name}: frontmatter name != directory")
        if not re.fullmatch(r"[a-z0-9]+(-[a-z0-9]+)*", name) or len(name) > 64:
            problems.append(f"{name}: name not spec-compliant")
        dm = re.search(r"^description:\s*>?-?\s*\n?(.*?)(?=^\w[\w-]*:|\Z)", fm, re.S | re.M)
        desc = " ".join(dm.group(1).split()) if dm else ""
        if not desc:
            problems.append(f"{name}: missing description")
        elif len(desc) > 1024:
            problems.append(f"{name}: description {len(desc)} chars > 1024")
        if "中文速览" not in text:
            problems.append(f"{name}: missing 中文速览 footer (run scripts/sync.py)")
        for pat in DANGEROUS:
            if re.search(pat, text):
                problems.append(f"{name}: dangerous pattern /{pat}/")
        print(f"{name}: description {len(desc)} chars, {text.count(chr(10))} lines")
    for p in problems:
        print("FAIL", p)
    print(f"{len(skills)} skills, {len(problems)} problems")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
