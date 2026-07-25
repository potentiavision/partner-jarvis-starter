#!/usr/bin/env python3
"""Cross-platform source validation for Partner Jarvis Starter."""
from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REQUIRED = [
    "README.md",
    "CLAUDE.md",
    "setup-partner-jarvis.ps1",
    "scripts/verify-setup.ps1",
    "config/operator_profile.template.json",
    ".claude/skills/safe-operator/SKILL.md",
    ".claude/skills/session-continuity/SKILL.md",
    ".claude/skills/project-bootstrap/SKILL.md",
    "docs/AI_SETUP_RUNBOOK.md",
    ".gitignore",
]

errors: list[str] = []
for relative in REQUIRED:
    path = ROOT / relative
    if not path.is_file() or path.stat().st_size == 0:
        errors.append(f"missing or empty: {relative}")

try:
    profile = json.loads((ROOT / "config/operator_profile.template.json").read_text(encoding="utf-8"))
except Exception as exc:
    errors.append(f"invalid profile template JSON: {exc}")
    profile = {}

for field in (
    "external_actions_require_approval",
    "credential_use_requires_approval",
    "destructive_actions_require_approval",
    "production_changes_require_approval",
    "software_install_requires_approval",
):
    if profile.get("authority", {}).get(field) is not True:
        errors.append(f"unsafe approval default: {field}")

for relative in ("README.md", "CLAUDE.md", "docs/AI_SETUP_RUNBOOK.md"):
    text = (ROOT / relative).read_text(encoding="utf-8") if (ROOT / relative).is_file() else ""
    for forbidden in ("gho_", "github_pat_", "sk-ant-", "BEGIN PRIVATE KEY"):
        if forbidden in text:
            errors.append(f"possible credential in {relative}: {forbidden}")

if errors:
    print(json.dumps({"ok": False, "errors": errors}, indent=2))
    raise SystemExit(1)
print(json.dumps({"ok": True, "required_files": len(REQUIRED), "approval_defaults": "safe"}, indent=2))
