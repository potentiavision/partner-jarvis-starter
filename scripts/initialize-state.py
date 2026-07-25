#!/usr/bin/env python3
"""Create missing partner-owned state without overwriting onboarding answers."""
from __future__ import annotations

import json
import shutil
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
created: list[str] = []

def copy_missing(source: str, target: str) -> None:
    src, dst = ROOT / source, ROOT / target
    if not dst.exists():
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(src, dst)
        created.append(target)

copy_missing("config/operator_profile.template.json", "config/operator_profile.json")
copy_missing("state/ACTIVE_GOAL.template.json", "state/ACTIVE_GOAL.json")

markdown_defaults = {
    "state/SESSION_STATE.md": "# Session State\n\n- Active goal: onboarding required\n- Current focus: complete full-stack setup\n- Current blocker: partner identity and provider authentication pending\n- Exact next action: complete operator profile and active goal\n",
    "state/DECISIONS.md": "# Decisions\n\nDurable architectural and operating decisions only.\n",
    "state/ACTION_LOG.md": "# Action Log\n",
}
for relative, body in markdown_defaults.items():
    path = ROOT / relative
    if not path.exists():
        path.write_text(body, encoding="utf-8")
        created.append(relative)

log = ROOT / "state/ACTION_LOG.md"
with log.open("a", encoding="utf-8") as handle:
    handle.write(f"\n- {datetime.now(timezone.utc).isoformat()} — State initialization checked; created {len(created)} missing files.\n")

print(json.dumps({"ok": True, "created": created, "preserved_existing": True}, indent=2))
