# Partner Jarvis Full-Stack Starter

A sanitized template of a local operator stack: **Pi + optional Focusa + Claude/provider access + skills + guardrails + continuity + heartbeat + verification**.

It contains architecture, not Joshua's private system state. It includes no client records, credentials, sessions, cookies, provider tokens, personal memory, or production access.

## What the partner needs to do

Send their existing local AI this repository URL:

**https://github.com/potentiavision/partner-jarvis-starter**

Then paste the master prompt in [docs/AI_SETUP_RUNBOOK.md](docs/AI_SETUP_RUNBOOK.md). The AI should explain each machine-changing step and request approval before executing it.

## Recommended rollout for an HP Windows laptop

Start with **native Windows Pi** when avoiding interruption matters. It installs the operator harness, guardrails, state, heartbeat, and verification without enabling Windows features or planning a restart:

```powershell
powershell -ExecutionPolicy Bypass -File .\setup-native-pi.ps1
powershell -ExecutionPolicy Bypass -File .\setup-native-pi.ps1 -Apply
```

Use **WSL2 Ubuntu later** for the closest Focusa parity. Focusa currently has Unix-oriented source/runtime surfaces with no verified native-Windows release. If Windows reports a pending restart while enabling WSL2, do not bypass it; continue with native Pi and schedule the restart safely.

## Full WSL2 quick start

```powershell
git clone https://github.com/potentiavision/partner-jarvis-starter.git
cd partner-jarvis-starter
powershell -ExecutionPolicy Bypass -File .\setup-full-operator.ps1
```

That first command is a preview. After reviewing the changes:

```powershell
powershell -ExecutionPolicy Bypass -File .\setup-full-operator.ps1 -Apply -InstallWsl
```

Restart if Windows requests it. Complete Ubuntu's first-launch username/password setup. Then preview the WSL bootstrap again and apply it.

Focusa is optional and license-gated:

```powershell
powershell -ExecutionPolicy Bypass -File .\setup-full-operator.ps1 -Apply -IncludeFocusaEvaluation
```

Read [docs/FOCUSA_LICENSE_AND_SETUP.md](docs/FOCUSA_LICENSE_AND_SETUP.md) first. The current runtime warns that evaluation is not licensed for commercial use.

## Start the operator

Native Windows:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\start-native-operator.ps1
```

Ubuntu/WSL full path:

```bash
./scripts/start-operator.sh
```

On first Pi use, authenticate with the **partner's own** provider account through Pi's login flow. Never provide Joshua's credentials.

## Included layers

- Pi coding-agent harness pinned in `config/stack-manifest.json`
- Optional pinned Focusa source build and Pi bridge
- Generic global and project agent instructions
- Context hydration and anti-cross-project guardrails
- Safe-operator, continuity, bootstrap, and heartbeat skills
- Blank partner identity and active-goal templates
- Source-of-truth policy, canonical system map, and capability matrix
- Local read-only operator heartbeat
- Read-only inventory that preserves existing Claude skills, plugins, connectors, and browser integration
- Full-stack verification and GitHub Windows CI
- Idempotent setup and crash-safe startup route

See [docs/PARITY_MATRIX.md](docs/PARITY_MATRIX.md) for what is included, replaced, optional, or deliberately excluded.

## Security defaults

Allowed by default: read, analyze, plan, draft, reversible repository-local edits, tests, continuity updates.

Exact approval required: installation, credentials, external messages, publishing, spending, deletion, deployment, production, customer accounts, or autonomous work-loop activation.

## Verification

Source-only:

```bash
python3 scripts/verify-source.py
python3 scripts/verify-full-stack.py --source-only
```

Initialized WSL runtime:

```bash
python3 scripts/verify-full-stack.py --require-focusa
python3 scripts/operator_heartbeat.py
focusa status --json
pi --version
```

## Privacy promise

This repository does not clone Joshua's Jarvis. It recreates reusable operating patterns with empty, partner-owned state. Every identity, goal, workflow, account, credential, and business fact must come directly from the partner.
