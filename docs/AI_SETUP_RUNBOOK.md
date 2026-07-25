# AI Setup Runbook — Full Local Operator

## Master prompt to paste into the partner's current AI

> Build my complete local operator setup from this repository:
>
> https://github.com/potentiavision/partner-jarvis-starter
>
> Read `README.md`, `AGENTS.md`, `CLAUDE.md`, `docs/FULL_STACK_ARCHITECTURE.md`, `docs/PARITY_MATRIX.md`, `docs/FOCUSA_LICENSE_AND_SETUP.md`, and this runbook completely before acting.
>
> Guide me through Windows + WSL2 Ubuntu + Pi + optional Focusa setup. Start with dry runs. Explain every machine-changing command and ask my exact approval before installing software, changing Windows/WSL settings, authenticating accounts, or enabling Focusa evaluation. Use only my identity, business information, goals, accounts, and credentials. Never request or import Joshua's private data, memory, clients, sessions, API keys, cookies, or system files.
>
> Continue through installation, onboarding, source-of-truth setup, skills, heartbeat, verification, Pi provider login, and one Focusa Workpoint checkpoint/resume proof. Stop only for actions that require me, licensing decisions, authentication, restart, or an unresolved failed check. Do not enable external messaging, deployment, production, spending, deletion, credentials-based automation, or autonomous work loops.

## Completion definition

Setup is complete only when all applicable items pass:

1. Repository is cloned into a partner-owned folder.
2. Source verifiers pass.
3. WSL2 Ubuntu is installed and initialized.
4. Node meets the pinned minimum.
5. Pi matches the pinned version.
6. Partner authenticates their own chosen provider.
7. Partner profile and active goal contain no `REQUIRED` placeholders.
8. Required state, policy, system map, and capability matrix are readable.
9. Operator heartbeat reports ready.
10. If Focusa is used, licensing is confirmed for intended use, daemon is healthy, extension/tools load, and a checkpoint/resume cycle succeeds.
11. Pi starts from this repository and correctly hydrates partner context.
12. One partner workflow is defined with trigger, source of truth, output, approval boundary, and success evidence.
13. No secrets or Joshua-specific data appear in tracked files.
14. External and autonomous authority remain disabled.

## Step 1 — Inventory, preserve, and preview

The partner may already have Claude, official Anthropic skills, plugins, connectors, or browser integration. Preserve them. Do not reinstall, replace, or delete working components merely to make the setup look uniform.

In Windows PowerShell:

```powershell
git clone https://github.com/potentiavision/partner-jarvis-starter.git
cd partner-jarvis-starter
powershell -ExecutionPolicy Bypass -File .\scripts\inventory-existing-ai.ps1 -WriteReport
python scripts\verify-source.py
powershell -ExecutionPolicy Bypass -File .\setup-full-operator.ps1
```

Read `state/reports/EXISTING_AI_INVENTORY.json`. Use it only to determine what is missing. It records command availability and skill/plugin names without reading credentials or file contents.

If Git or Python is absent, explain official installation or GitHub ZIP alternatives and obtain approval before installing anything.

## Step 2 — Start Pi without a planned restart

The partner already has a supported Node/npm runtime, so preview the native path:

```powershell
powershell -ExecutionPolicy Bypass -File .\setup-native-pi.ps1
```

After exact approval:

```powershell
powershell -ExecutionPolicy Bypass -File .\setup-native-pi.ps1 -Apply
```

This adds Pi, generic operator instructions, blank state, heartbeat, and verification without enabling WSL, changing Windows features, or planning a restart. Start it with:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\start-native-operator.ps1
```

## Step 3 — Add WSL2 Ubuntu only when convenient

Run `wsl --status` and `wsl --version` first. If Windows already has WSL2 enabled and only Ubuntu is missing, installing the Ubuntu distribution may complete without a restart. After exact approval, run PowerShell as Administrator:

```powershell
powershell -ExecutionPolicy Bypass -File .\setup-full-operator.ps1 -Apply -InstallWsl
```

If Windows explicitly reports that a restart is required, do not bypass the pending security/kernel restart. Keep using native Pi and schedule the restart safely. Afterward, launch Ubuntu once and let the partner choose their own Linux username/password.

Then preview and apply the WSL base stack:

```powershell
powershell -ExecutionPolicy Bypass -File .\setup-full-operator.ps1
powershell -ExecutionPolicy Bypass -File .\setup-full-operator.ps1 -Apply
```

This installs required WSL packages and pinned Pi. It does not authenticate providers or install Focusa.

## Step 4 — Decide Focusa licensing

Read `docs/FOCUSA_LICENSE_AND_SETUP.md`. The current runtime's evaluation warning does not permit commercial use. The partner must either:

- use it only for valid evaluation;
- obtain appropriate commercial rights; or
- continue with Pi without Focusa.

Only after that decision and explicit approval:

```powershell
powershell -ExecutionPolicy Bypass -File .\setup-full-operator.ps1 -Apply -IncludeFocusaEvaluation
```

## Step 5 — Partner onboarding

Run the original profile setup if needed:

```powershell
powershell -ExecutionPolicy Bypass -File .\setup-partner-jarvis.ps1
```

Collect only the partner's:

- name, business, and role
- long-term goal and current priority
- 30-day success definition
- normal workflows and source systems
- first workflow
- explicit approval preferences

Update `state/ACTIVE_GOAL.json` from its template using confirmed answers. Do not invent missing facts.

## Step 6 — Provider authentication

Start the operator from Ubuntu:

```bash
./scripts/start-operator.sh
```

Inside Pi, use its `/login` flow for the partner's chosen provider. The partner enters credentials themselves. Do not put keys in repository files, prompts, logs, or screenshots.

Preserve the partner's existing Claude Code/Desktop configuration, official Anthropic skills, plugins, connectors, and browser integration. Pi becomes the primary operator harness for parity while Claude remains available. Both should read repository instructions; neither should overwrite the other's authentication or installed capabilities.

## Step 7 — Prove hydration and continuity

Ask Pi to:

1. verify project identity;
2. read all required context files;
3. restate partner identity, active goal, focus, blocker, and next action;
4. create a Focusa Workpoint for the first workflow;
5. capture one local verification result as evidence;
6. checkpoint the Workpoint;
7. restart/resume and correctly recover the exact next action.

If Focusa is not installed, use `state/SESSION_STATE.md` continuity and mark Focusa proof pending.

## Step 8 — Final verification

From WSL:

```bash
python3 scripts/verify-source.py
python3 scripts/verify-full-stack.py --source-only
python3 scripts/initialize-state.py
python3 scripts/operator_heartbeat.py
python3 scripts/verify-full-stack.py
```

When Focusa is installed:

```bash
focusa status --json
python3 scripts/verify-full-stack.py --require-focusa
```

Inspect `state/reports/FULL_STACK_VERIFY_latest.json` and `OPERATOR_HEARTBEAT_latest.md`. Repair failed checks; never hide or waive them.

## Step 9 — Define the first workflow

Ask:

- What triggers this workflow?
- Which source contains the truth?
- What should the system prepare?
- What must require approval?
- What evidence proves success?

Write the confirmed result to `docs/FIRST_WORKFLOW.md`. Keep it local and draft-first.

## Troubleshooting

- **PowerShell policy:** use process-scoped `-ExecutionPolicy Bypass`; do not weaken machine policy globally.
- **WSL requires restart:** checkpoint the current step and resume after restart.
- **Ubuntu path problems:** clone inside the WSL home directory if `/mnt/c` permissions or performance cause issues.
- **Pi missing:** rerun `scripts/bootstrap-wsl.sh --apply` inside WSL.
- **Focusa build fails:** preserve logs without secrets, run `focusa doctor` only if CLI exists, and continue Pi-only until repaired.
- **Focusa commercial warning:** do not use it for business operations until appropriate rights are confirmed.
- **Scope mismatch:** stop, verify repository root, and never trust cross-project state.
- **External capability request:** use safe-operator skill and request exact approval; do not broaden authority silently.
