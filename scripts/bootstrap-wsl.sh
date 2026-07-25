#!/usr/bin/env bash
set -euo pipefail

MODE="dry-run"
WITH_FOCUSA="false"
for arg in "$@"; do
  case "$arg" in
    --dry-run) MODE="dry-run" ;;
    --apply) MODE="apply" ;;
    --with-focusa-eval) WITH_FOCUSA="true" ;;
    *) echo "Unknown argument: $arg" >&2; exit 2 ;;
  esac
done

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MANIFEST="$ROOT/config/stack-manifest.json"
PI_VERSION="$(python3 -c 'import json; print(json.load(open("'"$MANIFEST"'"))["components"]["pi"]["version"])' 2>/dev/null || echo 0.82.0)"
FOCUSA_TAG="$(python3 -c 'import json; print(json.load(open("'"$MANIFEST"'"))["components"]["focusa"]["tag"])' 2>/dev/null || echo v0.9.121-dev)"
FOCUSA_REPO="https://github.com/Startempire-Wire/focusa.git"
FOCUSA_SRC="$HOME/.local/share/partner-jarvis/focusa-src"

cat <<EOF
Partner operator WSL bootstrap
Mode: $MODE
Repository: $ROOT
Pi: $PI_VERSION
Focusa evaluation requested: $WITH_FOCUSA

Planned system changes when --apply is used:
- apt packages: build-essential, curl, git, pkg-config, libssl-dev, python3
- Node >=22.19 through nvm when needed
- global Pi package pinned to $PI_VERSION
- optional Rust toolchain and Focusa source build pinned to $FOCUSA_TAG
- partner-owned Pi instructions and Focusa skills under ~/.pi/agent

No provider login, credentials, external messaging, autonomous work loop, or Joshua data.
EOF

if [[ "$MODE" != "apply" ]]; then
  echo "Dry run complete."
  exit 0
fi

if ! grep -qi microsoft /proc/version 2>/dev/null; then
  echo "This installer must run inside WSL2." >&2
  exit 1
fi

sudo apt-get update
sudo apt-get install -y build-essential curl git pkg-config libssl-dev python3 ca-certificates

node_ok="false"
if command -v node >/dev/null 2>&1; then
  node_major="$(node -p 'process.versions.node.split(".")[0]')"
  node_minor="$(node -p 'process.versions.node.split(".")[1]')"
  if (( node_major > 22 || (node_major == 22 && node_minor >= 19) )); then node_ok="true"; fi
fi
if [[ "$node_ok" != "true" ]]; then
  export NVM_DIR="$HOME/.nvm"
  if [[ ! -s "$NVM_DIR/nvm.sh" ]]; then
    curl -fsSL https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | bash
  fi
  # shellcheck disable=SC1090
  source "$NVM_DIR/nvm.sh"
  nvm install 22
  nvm alias default 22
fi

npm install --global "@earendil-works/pi-coding-agent@$PI_VERSION"
mkdir -p "$HOME/.pi/agent" "$HOME/.local/bin"
install -m 0644 "$ROOT/AGENTS.md" "$HOME/.pi/agent/AGENTS.md"

if [[ "$WITH_FOCUSA" == "true" ]]; then
  cat <<'EOF'
FOCUSA LICENSE NOTICE:
The current runtime reports an evaluation tier that does not permit commercial use.
Continue only for evaluation or after obtaining appropriate Focusa commercial rights.
The installer does not grant or imply a commercial license.
EOF
  if ! command -v cargo >/dev/null 2>&1; then
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal
    # shellcheck disable=SC1090
    source "$HOME/.cargo/env"
  fi
  mkdir -p "$(dirname "$FOCUSA_SRC")"
  if [[ ! -d "$FOCUSA_SRC/.git" ]]; then
    git clone --filter=blob:none --branch "$FOCUSA_TAG" --depth 1 "$FOCUSA_REPO" "$FOCUSA_SRC"
  else
    git -C "$FOCUSA_SRC" fetch --tags --force origin "$FOCUSA_TAG"
    git -C "$FOCUSA_SRC" checkout --detach "$FOCUSA_TAG"
  fi
  cargo build --manifest-path "$FOCUSA_SRC/Cargo.toml" --release --workspace
  for binary in focusa focusa-daemon focusa-tui; do
    if [[ -x "$FOCUSA_SRC/target/release/$binary" ]]; then
      install -m 0755 "$FOCUSA_SRC/target/release/$binary" "$HOME/.local/bin/$binary"
    fi
  done
  export PATH="$HOME/.local/bin:$PATH"
  pi install "$FOCUSA_SRC/apps/pi-extension"
  if [[ -d "$FOCUSA_SRC/apps/pi-extension/skills" ]]; then
    mkdir -p "$HOME/.pi/agent/skills"
    cp -R "$FOCUSA_SRC/apps/pi-extension/skills/." "$HOME/.pi/agent/skills/"
  fi
fi

python3 "$ROOT/scripts/initialize-state.py"
python3 "$ROOT/scripts/operator_heartbeat.py"
python3 "$ROOT/scripts/verify-full-stack.py" $( [[ "$WITH_FOCUSA" == "true" ]] && echo --require-focusa )

echo "Bootstrap completed. Run: $ROOT/scripts/start-operator.sh"
