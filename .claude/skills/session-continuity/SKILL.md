---
name: session-continuity
description: Use at session start, session end, project switches, or whenever current goal and next action are uncertain.
---

# Session Continuity

## Start

1. Verify the current repository path.
2. Read `config/operator_profile.json`, `state/SESSION_STATE.md`, and `state/DECISIONS.md`.
3. Summarize active goal, current focus, blocker, and exact next action.
4. If files conflict, ask the operator which fact is current before acting.

## End or switch

1. Update `state/SESSION_STATE.md` with verified current truth.
2. Include one exact next action and all unresolved blockers.
3. Append checks and outcomes to `state/ACTION_LOG.md`.
4. Add only durable architectural choices to `state/DECISIONS.md`.
5. Never store secrets or raw private conversations.
