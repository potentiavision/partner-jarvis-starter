#!/usr/bin/env python3
"""Generate a local, read-only operator awareness report."""
from __future__ import annotations

import json
import shutil
import subprocess
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REPORT_DIR = ROOT / "state/reports"
REPORT_DIR.mkdir(parents=True, exist_ok=True)

def load(relative: str):
    path = ROOT / relative
    try:
        return json.loads(path.read_text(encoding="utf-8-sig"))
    except Exception:
        return None

def version(command: list[str]) -> str | None:
    if not shutil.which(command[0]): return None
    try:
        return subprocess.run(command, capture_output=True, text=True, timeout=10).stdout.strip().splitlines()[0]
    except Exception:
        return None

profile = load("config/operator_profile.json")
goal = load("state/ACTIVE_GOAL.json")
required = [
    "config/operator_profile.json", "state/ACTIVE_GOAL.json",
    "state/SOURCE_OF_TRUTH_POLICY.json", "state/SYSTEM_MAP.json",
    "state/TOOL_CAPABILITY_MATRIX.json", "state/SESSION_STATE.md",
]
missing = [p for p in required if not (ROOT / p).is_file()]
packet = {
    "schema_version": "1.0",
    "generated_at": datetime.now(timezone.utc).isoformat(),
    "status": "ready" if not missing else "blocked_missing_context",
    "identity": {
        "name": (profile or {}).get("operator", {}).get("name", "REQUIRED"),
        "business": (profile or {}).get("operator", {}).get("business_name", "REQUIRED"),
    },
    "active_goal": (goal or {}).get("one_true_goal", "REQUIRED"),
    "current_focus": (goal or {}).get("current_focus", "complete onboarding"),
    "missing_required_context": missing,
    "runtime": {
        "pi": version(["pi", "--version"]),
        "focusa": version(["focusa", "--version"]),
        "python": version(["python3", "--version"]),
        "git": version(["git", "--version"]),
    },
    "authority": "observe_and_local_draft_only",
    "next_action": "Complete onboarding" if missing or "REQUIRED" in json.dumps({"profile": profile, "goal": goal}) else "Start Pi and establish the first Focusa Workpoint",
}
json_path = REPORT_DIR / "OPERATOR_HEARTBEAT_latest.json"
json_path.write_text(json.dumps(packet, indent=2) + "\n", encoding="utf-8")
md = ["# Operator Heartbeat", "", f"Status: `{packet['status']}`", f"Generated: `{packet['generated_at']}`", "", f"Goal: {packet['active_goal']}", f"Focus: {packet['current_focus']}", f"Next: {packet['next_action']}", "", "External authority remains disabled."]
(REPORT_DIR / "OPERATOR_HEARTBEAT_latest.md").write_text("\n".join(md) + "\n", encoding="utf-8")
print(json.dumps(packet, indent=2))
