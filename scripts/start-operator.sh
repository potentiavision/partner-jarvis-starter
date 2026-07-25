#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

if ! command -v pi >/dev/null 2>&1; then
  echo "Pi is missing. Run: bash $ROOT/scripts/bootstrap-wsl.sh --apply" >&2
  exit 1
fi

python3 "$ROOT/scripts/operator_heartbeat.py" >/dev/null

if command -v focusa >/dev/null 2>&1; then
  if ! focusa status --json >/dev/null 2>&1; then
    echo "Starting Focusa local daemon..."
    focusa start >/dev/null
    sleep 2
  fi
  if ! focusa status --json >/dev/null 2>&1; then
    echo "Focusa did not become healthy. Run 'focusa doctor' before continuing." >&2
    exit 1
  fi
else
  echo "Focusa is not installed. Pi will start without Focusa continuity." >&2
fi

cd "$ROOT"
echo "Starting Pi in $ROOT"
echo "On first use, authenticate only with the partner's own provider account using Pi's /login flow."
exec pi
