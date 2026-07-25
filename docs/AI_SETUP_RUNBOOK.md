# AI Setup Runbook

This file tells the partner's local Claude exactly how to establish and verify the starter without accessing Joshua's systems.

## Completion definition

Setup is complete only when:

1. the repository exists in a partner-owned local folder;
2. Git and Claude Code are available;
3. `setup-partner-jarvis.ps1` completes;
4. `config/operator_profile.json` contains no `REQUIRED` placeholders;
5. `scripts/verify-setup.ps1` reports `setup_ok: true`;
6. Claude can restate the active goal and next action from `state/SESSION_STATE.md`;
7. the operator confirms the first workflow and its approval boundary;
8. no secrets or private Joshua/client data are present.

## Instructions for Claude

### 1. Inspect before acting

- Confirm Windows and PowerShell are available.
- Confirm the chosen install folder with the operator.
- Check whether `git` and `claude` commands exist.
- Do not install missing software until the operator explicitly approves that installation.

### 2. Obtain the repository

If Git exists:

```powershell
git clone https://github.com/potentiavision/partner-jarvis-starter.git partner-jarvis
cd partner-jarvis
```

If Git is unavailable, ask the operator to approve installing Git or have them download the GitHub ZIP and extract it. Never request Joshua's GitHub credentials.

### 3. Preview setup

```powershell
powershell -ExecutionPolicy Bypass -File .\setup-partner-jarvis.ps1 -DryRun
```

Explain the result. Setup only creates repository-local profile, state, and report files.

### 4. Run onboarding

After operator approval:

```powershell
powershell -ExecutionPolicy Bypass -File .\setup-partner-jarvis.ps1
```

Ask the operator directly for their own name, business, role, long-term goal, current priority, and 30-day definition of done. Do not reuse Joshua's identity or business context.

### 5. Verify

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\verify-setup.ps1
```

Read `state/reports/SETUP_REPORT.json`. If `setup_ok` is false, repair only the missing local file and rerun verification. If `onboarding_complete` is false, finish the profile questions.

### 6. Establish the first workflow

Ask for one workflow only:

- What triggers it?
- What source contains the truth?
- What output should Claude prepare?
- What must always require approval?
- What evidence proves success?

Write the confirmed workflow to `docs/FIRST_WORKFLOW.md`. Keep execution draft-first.

### 7. Prove continuity

Update `state/SESSION_STATE.md`, restart Claude in this repository, and verify that Claude reads the file and correctly states:

- active goal
- current focus
- blocker
- exact next action

Append the verified result to `state/ACTION_LOG.md`.

## Troubleshooting

### PowerShell blocks script execution

Use the process-scoped command shown above with `-ExecutionPolicy Bypass`. Do not weaken machine-wide execution policy.

### Claude command is missing

Open Anthropic's official Claude Code installation documentation. Explain the proposed install and ask permission before running it.

### Git command is missing

Use GitHub ZIP download or ask permission to install Git from the official Git website.

### Verification says the profile is missing

Rerun `setup-partner-jarvis.ps1`. Existing profiles are preserved.

### Verification says onboarding is incomplete

Open `config/operator_profile.json`, replace only `REQUIRED` values using answers from the partner, set `onboarding.completed` to true, and update `onboarding.updated_at`.

### A requested capability needs email, credentials, publishing, money, deletion, or production

Stop. Use the `safe-operator` skill, prepare a preview, and request exact approval. Do not silently broaden authority.
