#!/usr/bin/env python3
"""Sync .claude-plugin/marketplace.json plugin versions from each SKILL.md.

SKILL.md's `metadata.version` is the source of truth -- it ships with the
skill in every distribution channel, so it's what actually gets bumped when a
skill changes. marketplace.json only exists for the Claude Code plugin
schema, and is derived, never hand-edited.

Usage:
  scripts/sync_versions.py --check   exit 1 and print mismatches, change nothing
  scripts/sync_versions.py           rewrite marketplace.json in place
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MARKETPLACE = ROOT / ".claude-plugin" / "marketplace.json"

VERSION_RE = re.compile(r'^\s*version:\s*"([^"]+)"\s*$', re.MULTILINE)


def skill_version(skill_name):
    skill_md = ROOT / skill_name / "SKILL.md"
    frontmatter = skill_md.read_text().split("---", 2)[1]
    match = VERSION_RE.search(frontmatter)
    if not match:
        sys.exit(f"error: {skill_md} has no metadata.version")
    return match.group(1)


def main():
    check_only = "--check" in sys.argv[1:]
    data = json.loads(MARKETPLACE.read_text())

    mismatches = []
    for plugin in data["plugins"]:
        name = plugin["name"]
        if not (ROOT / name / "SKILL.md").exists():
            continue
        want = skill_version(name)
        have = plugin["version"]
        if want != have:
            mismatches.append((name, have, want))
            plugin["version"] = want

    if not mismatches:
        print("versions already in sync")
        return

    for name, have, want in mismatches:
        print(f"{name}: marketplace.json={have} SKILL.md={want}")

    if check_only:
        sys.exit(1)

    MARKETPLACE.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n")
    print(f"synced {len(mismatches)} version(s) into marketplace.json")


if __name__ == "__main__":
    main()
