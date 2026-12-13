#!/usr/bin/env bash
# Phase 0 — Bootstrap
#
# Prepares the machine to build Jarvis: checks/install prerequisites
# (git, curl, uv), creates the project directory layout under
# $JARVIS_HOME (default: ~/jarvis), and clones the OpenJarvis source.
#
# This script does NOT install Ollama, pull models, or install OpenJarvis's
# Python dependencies — that's Phase 1. Phase 0 only makes sure the ground
# is there to build on. Idempotent: safe to re-run.
#
# Usage:
#   ./phase0_bootstrap.sh
#   JARVIS_HOME=/custom/path ./phase0_bootstrap.sh

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"

OPENJARVIS_REPO_URL="https://github.com/open-jarvis/OpenJarvis.git"

trap 'log_err "Phase 0 failed on line $LINENO. Nothing partial was marked done — re-run after fixing."' ERR

log_info "=== Phase 0: Bootstrap ==="
detect_os
log_info "Detected OS: $JARVIS_OS"
[ "$JARVIS_OS" = "unknown" ] && log_warn "Unrecognized OS — proceeding, but you're off the tested path (macOS/Linux)."

# ---- 1. Core prerequisites ------------------------------------------------
log_info "Checking core prerequisites (git, curl)..."
require_cmd git  "Install git via your OS package manager (e.g. 'apt install git', 'brew install git')."
require_cmd curl "Install curl via your OS package manager."
log_ok "git and curl present."

# ---- 2. uv (Python package/venv manager OpenJarvis is built around) ------
if have_cmd uv; then
  log_ok "uv already installed ($(uv --version))."
else
  log_info "Installing uv (astral.sh installer)..."
  curl -LsSf https://astral.sh/uv/install.sh | sh
  # The installer typically places uv in ~/.local/bin or ~/.cargo/bin.
  export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"
  have_cmd uv || die "uv install finished but 'uv' is still not on PATH. Open a new shell and re-run this script."
  log_ok "uv installed ($(uv --version))."
fi

# ---- 3. Python 3.11–3.13 (OpenJarvis's supported range) --------------------
log_info "Ensuring a usable Python (3.11–3.13) is available to uv..."
if ! uv python list 2>/dev/null | grep -Eq '3\.(11|12|13)\.'; then
  log_info "No 3.11–3.13 interpreter found under uv — installing Python 3.12."
  uv python install 3.12
fi
log_ok "Python 3.11–3.13 available to uv."

# ---- 4. Project directory layout ------------------------------------------
log_info "Creating project layout under $JARVIS_HOME ..."
mkdir -p "$JARVIS_LOG_DIR" "$JARVIS_STATE_DIR" "$JARVIS_CONFIG_DIR"
log_ok "Layout ready:"
log_info "  $JARVIS_HOME/"
log_info "  ├── OpenJarvis/   (source checkout, next step)"
log_info "  ├── logs/         (this build's logs)"
log_info "  ├── state/        (phase completion markers)"
log_info "  └── configs/      (generated config.toml lands here)"

# ---- 5. Clone OpenJarvis ----------------------------------------------------
if [ -d "$JARVIS_REPO_DIR/.git" ]; then
  log_ok "OpenJarvis already cloned at $JARVIS_REPO_DIR — leaving it as-is."
  log_info "(To get latest: cd $JARVIS_REPO_DIR && git pull)"
else
  log_info "Cloning OpenJarvis (shallow) into $JARVIS_REPO_DIR ..."
  git clone --depth 1 "$OPENJARVIS_REPO_URL" "$JARVIS_REPO_DIR"
  log_ok "Cloned. HEAD: $(git -C "$JARVIS_REPO_DIR" log -1 --format='%h %s')"
fi

mark_phase_done "phase0_bootstrap"
log_ok "=== Phase 0 complete ==="
log_info "Next: ./phase1_environment.sh"
