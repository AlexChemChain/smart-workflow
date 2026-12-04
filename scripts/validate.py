#!/usr/bin/env python3
"""Deterministic budget & integrity gate for Smart Workflow."""
import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent

EDITIONS = [
    ("en", ROOT / "rules" / "AGENTS.md", ROOT / "skills" / "smart-workflow"),
    ("ru", ROOT / "i18n" / "ru" / "rules" / "AGENTS.md", ROOT / "i18n" / "ru" / "skills" / "smart-workflow"),
]


def check_json_blocks(md_text: str, source: pathlib.Path) -> None:
    blocks = re.findall(r"```json\s*(.*?)```", md_text, flags=re.DOTALL)
    assert blocks, f"{source}: expected at least 1 JSON schema block"
    for idx, block in enumerate(blocks, 1):
        json.loads(block)
    print(f"  [OK] {source.relative_to(ROOT)}: {len(blocks)} valid JSON schema blocks")


def main() -> int:
    plugin = json.loads((ROOT / "plugin.json").read_text(encoding="utf-8"))
    assert plugin["name"] == "smart-workflow", "Invalid plugin name"
    print(f"[OK] plugin.json valid ({plugin['name']} v{plugin['version']})")

    for lang, rules_path, skill_dir in EDITIONS:
        skill_md = skill_dir / "SKILL.md"
        ref_md = skill_dir / "references" / "tier-l-templates.md"

        rules_bytes = len(rules_path.read_bytes())
        skill_bytes = len(skill_md.read_bytes())
        ref_bytes = len(ref_md.read_bytes())
        total_bytes = skill_bytes + ref_bytes

        print(f"[{lang.upper()}] rules={rules_bytes}B | SKILL.md={skill_bytes}B | ref={ref_bytes}B | total={total_bytes}B")

        assert rules_bytes < 900, f"[{lang}] AGENTS.md exceeds 900B budget ({rules_bytes}B)"
        assert skill_bytes < 10240, f"[{lang}] SKILL.md exceeds 10KB budget ({skill_bytes}B)"
        assert total_bytes < 30720, f"[{lang}] Skill folder exceeds 30KB budget ({total_bytes}B)"

        skill_text = skill_md.read_text(encoding="utf-8")
        assert skill_text.startswith("---\nname: smart-workflow\ndescription:"), f"[{lang}] Invalid SKILL.md frontmatter"
        assert "references/tier-l-templates.md" in skill_text, f"[{lang}] Missing reference pointer in SKILL.md"

        check_json_blocks(ref_md.read_text(encoding="utf-8"), ref_md)

    print("ALL SMART-WORKFLOW GATES PASSED.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
