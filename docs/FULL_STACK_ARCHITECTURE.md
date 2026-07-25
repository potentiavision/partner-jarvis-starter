# Full Local Operator Architecture

## Host layer: HP Windows

Windows owns the laptop, browser, files, and WSL2 lifecycle. The setup script makes no machine-wide change unless the partner explicitly invokes `-Apply -InstallWsl`.

## Operator layer: WSL2 Ubuntu

WSL2 provides the Unix-compatible environment used by the current Pi and Focusa workflow:

- Node 22 and Pi coding agent
- Python heartbeat and verification
- Git-based audit trail
- Optional Rust and Focusa evaluation build
- Partner-owned state and skills

## Reasoning and execution layer: Pi

Pi is the main interactive harness. It discovers repository `AGENTS.md`, project skills, installed packages, and models. The partner authenticates their own provider through Pi; no provider keys are shipped.

## Cognitive continuity layer: Focusa

When licensed and installed, Focusa supplies project identity, Trajectory, Workpoints, checkpoints, evidence, predictions, metacognition, and recovery. It starts empty for the partner and never receives Joshua's state.

## Operator kernel

The repository adds the reusable Jarvis patterns:

1. identity and one true goal
2. source-of-truth hierarchy
3. canonical system map
4. capability/authority matrix
5. context hydration gate
6. sense → decide → ask or act → verify → remember loop
7. local heartbeat and session reports
8. draft-first approval boundaries
9. evidence-backed completion
10. crash-safe checkpoint/resume

## Deliberately disconnected by default

Email, calendar, CRM, social platforms, VPS deployment, browser control, financial systems, and production credentials remain disabled. Each requires a separately reviewed adapter, source of truth, approval rule, and acceptance test.
