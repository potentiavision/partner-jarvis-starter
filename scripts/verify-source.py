#!/usr/bin/env python3
"""Cross-platform source and public-safety validation."""
from __future__ import annotations

import json
import re
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REQUIRED = [
    "README.md", "AGENTS.md", "CLAUDE.md", "LICENSE",
    "setup-partner-jarvis.ps1", "setup-full-operator.ps1", "setup-native-pi.ps1",
    "scripts/bootstrap-wsl.sh", "scripts/start-operator.sh", "scripts/start-native-operator.ps1",
    "scripts/initialize-state.py", "scripts/operator_heartbeat.py",
    "scripts/inventory-existing-ai.ps1", "scripts/verify-setup.ps1", "scripts/verify-full-stack.py",
    "config/operator_profile.template.json", "config/stack-manifest.json",
    "docs/AI_SETUP_RUNBOOK.md", "docs/FULL_STACK_ARCHITECTURE.md",
    "docs/PARITY_MATRIX.md", "docs/FOCUSA_LICENSE_AND_SETUP.md",
    "state/ACTIVE_GOAL.template.json", "state/SOURCE_OF_TRUTH_POLICY.json",
    "state/SYSTEM_MAP.json", "state/TOOL_CAPABILITY_MATRIX.json",
    ".claude/skills/safe-operator/SKILL.md",
    ".claude/skills/session-continuity/SKILL.md",
    ".claude/skills/project-bootstrap/SKILL.md",
    ".claude/skills/context-hydration/SKILL.md",
    ".claude/skills/operator-heartbeat/SKILL.md",
    ".github/workflows/verify.yml", ".gitignore",
]
errors: list[str] = []
for relative in REQUIRED:
    path = ROOT / relative
    if not path.is_file() or path.stat().st_size == 0:
        errors.append(f"missing or empty: {relative}")

json_files = [
    "config/operator_profile.template.json", "config/stack-manifest.json",
    "state/ACTIVE_GOAL.template.json", "state/SOURCE_OF_TRUTH_POLICY.json",
    "state/SYSTEM_MAP.json", "state/TOOL_CAPABILITY_MATRIX.json",
]
parsed = {}
for relative in json_files:
    try:
        parsed[relative] = json.loads((ROOT / relative).read_text(encoding="utf-8"))
    except Exception as exc:
        errors.append(f"invalid JSON {relative}: {exc}")

profile = parsed.get("config/operator_profile.template.json", {})
for field in (
    "external_actions_require_approval", "credential_use_requires_approval",
    "destructive_actions_require_approval", "production_changes_require_approval",
    "software_install_requires_approval",
):
    if profile.get("authority", {}).get(field) is not True:
        errors.append(f"unsafe profile approval default: {field}")

stack = parsed.get("config/stack-manifest.json", {})
default_auth = stack.get("default_authority", {})
for field in ("external_actions", "credentialed_actions", "destructive_actions", "production_actions", "autonomous_work_loop"):
    if default_auth.get(field) is not False:
        errors.append(f"unsafe stack authority default: {field}")

secret_patterns = {
    "github token": re.compile(r"gh[opsu]_[A-Za-z0-9_]{20,}"),
    "github fine token": re.compile(r"github_pat_[A-Za-z0-9_]{20,}"),
    "anthropic key": re.compile(r"sk-ant-[A-Za-z0-9_-]{20,}"),
    "aws key": re.compile(r"AKIA[0-9A-Z]{16}"),
    "private key": re.compile(r"BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY"),
    "absolute user path": re.compile(r"/Users/[A-Za-z0-9._-]+|C:\\\\Users\\\\[A-Za-z0-9._-]+", re.I),
}
try:
    tracked_names = {raw.decode(errors="replace") for raw in subprocess.run(["git", "ls-files", "-z"], cwd=ROOT, capture_output=True, check=True).stdout.split(b"\0") if raw}
except Exception:
    tracked_names = set()
all_names = {str(p.relative_to(ROOT)) for p in ROOT.rglob("*") if p.is_file() and ".git" not in p.parts}
for relative in sorted(tracked_names | all_names):
    if relative == "scripts/verify-source.py": continue
    path = ROOT / relative
    try: text = path.read_text(encoding="utf-8")
    except (UnicodeDecodeError, OSError): continue
    for label, pattern in secret_patterns.items():
        if pattern.search(text): errors.append(f"possible {label} in {relative}")

if errors:
    print(json.dumps({"ok": False, "errors": errors}, indent=2))
    raise SystemExit(1)
print(json.dumps({"ok": True, "required_files": len(REQUIRED), "json_files": len(json_files), "approval_defaults": "safe", "public_safety_scan": "clean"}, indent=2))
