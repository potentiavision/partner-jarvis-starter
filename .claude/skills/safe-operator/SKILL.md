---
name: safe-operator
description: Use before external, credentialed, financial, destructive, installation, deployment, publishing, or production-affecting actions.
---

# Safe Operator

1. State the exact proposed action, target, affected data/system, and whether it is reversible.
2. Read `CLAUDE.md` authority rules and `config/operator_profile.json`.
3. Classify the action:
   - local read/draft/reversible project edit: may proceed
   - external, credentialed, financial, destructive, install, publish, deploy, or production: approval required
4. If approval is required, present a preview and ask one precise yes/no question. Do not act until the operator explicitly approves that exact action.
5. Verify the result from evidence, not assumption.
6. Append the action and result to `state/ACTION_LOG.md`; never log secrets.

Approval to plan or draft is never approval to execute or send.
