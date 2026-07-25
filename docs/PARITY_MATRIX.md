# Sanitized Jarvis Parity Matrix

This matrix distinguishes reusable architecture from Joshua-specific data. “Parity” means the same operating pattern, not shared identity, memory, credentials, or business records.

| Layer in Joshua's setup | Partner template | Status | Boundary |
|---|---|---:|---|
| Pi coding-agent harness | Pinned npm install inside WSL2 | Included | Partner authenticates their own provider |
| Focusa daemon and CLI | Optional pinned source build inside WSL2 | Included with license gate | Runtime currently warns evaluation is not licensed for commercial use; partner must obtain appropriate rights before business use |
| Focusa Pi extension/tools | Install from pinned Focusa source checkout | Included | Local daemon only on `127.0.0.1` |
| Focusa skills | Installed with extension and verified | Included | Public reusable skills only |
| Claude Code | Detected and optional install guidance | Included | Partner uses their own Anthropic account |
| Agent startup instructions | Generic `AGENTS.md` and `CLAUDE.md` | Included | Partner identity replaces Joshua identity |
| Context hydration gate | Required files and context-hydration skill | Included | Missing context blocks generation/builds |
| Workpoint/checkpoint/resume | Focusa extension | Included | New partner-owned project scope |
| Trajectory/evidence/metacognition | Focusa extension | Included | Starts empty; no cross-project fallback |
| Guardrails/approval gates | Draft-first authority policy and safe-operator skill | Included | External/credential/destructive actions require approval |
| Memory/state structure | Blank JSON/Markdown state templates | Included | No client or personal data |
| Source-of-truth policy | Generic local hierarchy | Included | Partner confirms business-specific sources |
| Canonical system map | Generic stack map | Included | Prevents duplicate/disconnected tools |
| Capability matrix | Generic capability registry | Included | Starts observe/draft-only |
| Operator heartbeat | Local read-only Python heartbeat | Included | No scheduled or external sensing by default |
| Session bootstrap | Generated local heartbeat/session report | Included | No cloud mirror by default |
| Health/diagnostics | Full-stack verifier and startup checks | Included | Evidence saved locally |
| Crash recovery | Idempotent installer, startup script, Workpoint resume | Included | No destructive auto-repair |
| Git audit trail | Local repository and optional partner GitHub remote | Included | Publishing requires partner approval |
| UIAI browser engine | Optional future adapter | Excluded from v2 | Joshua's custom local engine is a separate project and is not required for core Pi/Focusa parity |
| VPS mirror/dashboard | Optional future deployment | Excluded by default | Requires hosting, authentication, and explicit approval |
| Email/social/calendar/CRM connectors | Blank capability slots only | Excluded by default | Credentials and outbound authority must never transfer |
| Joshua's client files, memory, sessions, prompts, and reports | Nothing copied | Excluded | Private and identity-specific |
| Joshua's API keys, OAuth sessions, cookies, and secrets | Nothing copied | Excluded | Partner must authenticate independently |
| Mac-specific launchers/menubar | WSL2 startup equivalent | Replaced | HP Windows target uses WSL2 Ubuntu |

## Why WSL2

Focusa's current public releases ship macOS binaries and its runtime assumes Unix-style paths in several surfaces. WSL2 provides a supported Linux-like environment and allows Pi, Rust, Focusa, Git, Python, and Claude tooling to operate together without pretending native Windows Focusa parity has been proven.

## Completion standard

Repository-level parity is complete when clean Windows CI validates the PowerShell handoff and WSL bootstrap syntax/source contracts. Device-level acceptance remains partner-owned: enable WSL2, authenticate their own providers, complete onboarding, confirm Focusa licensing for intended use, start Focusa, start Pi, and prove one checkpoint/resume cycle.
