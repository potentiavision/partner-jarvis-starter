#!/usr/bin/env python3
"""Verify source, initialized state, runtime commands, and safe authority defaults."""
from __future__ import annotations

import argparse
import json
import shutil
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument("--require-focusa", action="store_true")
parser.add_argument("--source-only", action="store_true")
args = parser.parse_args()

checks: list[dict] = []
def check(name: str, passed: bool, detail: str = "") -> None:
    checks.append({"name": name, "passed": bool(passed), "detail": detail})

required_source = [
    "AGENTS.md", "CLAUDE.md", "README.md", "setup-full-operator.ps1",
    "scripts/bootstrap-wsl.sh", "scripts/start-operator.sh",
    "scripts/initialize-state.py", "scripts/operator_heartbeat.py",
    "config/stack-manifest.json", "state/SOURCE_OF_TRUTH_POLICY.json",
    "state/SYSTEM_MAP.json", "state/TOOL_CAPABILITY_MATRIX.json",
]
for relative in required_source:
    check(f"source:{relative}", (ROOT / relative).is_file())

for relative in ("config/stack-manifest.json", "state/SOURCE_OF_TRUTH_POLICY.json", "state/SYSTEM_MAP.json", "state/TOOL_CAPABILITY_MATRIX.json"):
    try:
        json.loads((ROOT / relative).read_text(encoding="utf-8")); valid = True
    except Exception as exc:
        valid = False; check(f"json:{relative}", False, str(exc)); continue
    check(f"json:{relative}", valid)

manifest = json.loads((ROOT / "config/stack-manifest.json").read_text())
authority = manifest["default_authority"]
check("authority:external_disabled", authority["external_actions"] is False)
check("authority:credentials_disabled", authority["credentialed_actions"] is False)
check("authority:destructive_disabled", authority["destructive_actions"] is False)
check("authority:autonomous_loop_disabled", authority["autonomous_work_loop"] is False)

if not args.source_only:
    for cmd in ("git", "python3", "node", "npm", "pi"):
        check(f"command:{cmd}", shutil.which(cmd) is not None)
    if args.require_focusa:
        for cmd in ("cargo", "focusa", "focusa-daemon"):
            check(f"command:{cmd}", shutil.which(cmd) is not None)
    for relative in ("config/operator_profile.json", "state/ACTIVE_GOAL.json", "state/SESSION_STATE.md"):
        check(f"state:{relative}", (ROOT / relative).is_file())

failed = [item for item in checks if not item["passed"]]
report = {"schema_version": "2.0", "ok": not failed, "mode": "source" if args.source_only else "runtime", "checks": checks, "failures": failed}
report_dir = ROOT / "state/reports"
report_dir.mkdir(parents=True, exist_ok=True)
(report_dir / "FULL_STACK_VERIFY_latest.json").write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
print(json.dumps(report, indent=2))
raise SystemExit(0 if report["ok"] else 1)
