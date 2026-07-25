---
name: project-bootstrap
description: Use for first-time setup, setup repair, onboarding, and verification of the local operator foundation.
---

# Project Bootstrap

1. Read `README.md` and `CLAUDE.md` completely.
2. Run `scripts/verify-setup.ps1` read-only validation.
3. If setup is missing, ask approval to run `setup-partner-jarvis.ps1`; setup may create local files but must not install software automatically.
4. Inspect `config/operator_profile.json` for `REQUIRED` placeholders and ask only for missing information.
5. Help the operator define one first workflow using:
   - trigger/input
   - desired output
   - source of truth
   - approval boundary
   - success check
6. Save that workflow as a local draft under `docs/` only after confirmation.
7. Update continuity and run verification again.

Do not connect email, social accounts, credentials, production, or external automation during bootstrap.
