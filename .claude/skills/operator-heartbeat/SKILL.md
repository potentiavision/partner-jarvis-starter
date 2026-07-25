---
name: operator-heartbeat
description: Use to refresh local awareness, determine what changed, and select the next safe action without external execution.
---

# Operator Heartbeat

1. Run `python3 scripts/operator_heartbeat.py`.
2. Read `state/reports/OPERATOR_HEARTBEAT_latest.md` and JSON evidence.
3. Identify missing context, changed runtime state, active goal, and one highest-value next action.
4. Create local drafts only; never send, publish, authenticate, deploy, or schedule without exact approval.
5. Avoid repeating an already surfaced item unless evidence changed.
6. Update the session state and checkpoint Focusa after meaningful verified progress.
