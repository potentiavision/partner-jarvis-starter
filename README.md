# Partner Jarvis Starter

A safe, low-touch starter repository for running Claude Code as a local business operator on Windows.

This is **not a copy of Joshua's private Jarvis data**. It provides the reusable structure: guardrails, onboarding, skills, continuity, approval gates, and verification.

## The easiest setup

1. Install [Git](https://git-scm.com/download/win) and [Claude Code](https://docs.anthropic.com/en/docs/claude-code) if they are not already installed.
2. Open PowerShell.
3. Clone this repository and enter it:

```powershell
git clone https://github.com/potentiavision/partner-jarvis-starter.git partner-jarvis
cd partner-jarvis
```

4. Run:

```powershell
powershell -ExecutionPolicy Bypass -File .\setup-partner-jarvis.ps1
```

5. Start Claude from this folder:

```powershell
claude
```

6. Tell Claude: `Read CLAUDE.md, then run the project-bootstrap skill and tell me what you need from me.`

## One-message handoff to Claude

After this repository is public, the partner can paste this into Claude:

> Help me set up my local business operator from this repository: `https://github.com/potentiavision/partner-jarvis-starter`. Clone it into my user folder, read `README.md`, `CLAUDE.md`, and `docs/AI_SETUP_RUNBOOK.md`, run `setup-partner-jarvis.ps1`, and stop for my approval before installing software, changing system settings, using credentials, sending messages, publishing, spending money, deleting files, or touching production.

## What setup creates

- `config/operator_profile.json` — local identity and business context
- `state/SESSION_STATE.md` — current goal, focus, blockers, and next action
- `state/DECISIONS.md` — durable decision log
- `state/ACTION_LOG.md` — auditable action history
- `.claude/skills/` — safe operator, continuity, and setup skills
- `state/reports/SETUP_REPORT.json` — machine-readable verification report

## Safety defaults

Claude may read, analyze, draft, organize, and make reversible local edits in this repository. It must ask before:

- sending messages or publishing content
- using or changing credentials
- spending money or making purchases
- deleting or overwriting important data
- changing production systems
- installing software or changing machine-wide settings
- accessing client data that was not intentionally added

Secrets, client exports, and private data must never be committed.

## Verify or repair

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\verify-setup.ps1
```

The setup is idempotent: rerun it to repair missing generated files without overwriting an existing operator profile.

## Current scope

Version 1 establishes a reliable local foundation. It intentionally does not include autonomous email, social posting, banking, production access, or broad outbound actions.
