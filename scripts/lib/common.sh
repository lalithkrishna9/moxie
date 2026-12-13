#!/usr/bin/env bash
# common.sh — shared helpers for the Jarvis foundation build scripts.
# Sourced by phase0_bootstrap.sh and phase1_environment.sh. Not meant to be
# run directly.

# ---- colors / logging -------------------------------------------------
_C_RESET=$'\033[0m'
_C_BLUE=$'\033[1;34m'
_C_GREEN=$'\033[1;32m'
_C_YELLOW=$'\033[1;33m'
_C_RED=$'\033[1;31m'

log_info() { printf '%s[*]%s %s\n' "$_C_BLUE" "$_C_RESET" "$1"; }
log_ok()   { printf '%s[ok]%s %s\n' "$_C_GREEN" "$_C_RESET" "$1"; }
log_warn() { printf '%s[!]%s %s\n' "$_C_YELLOW" "$_C_RESET" "$1"; }
log_err()  { printf '%s[x]%s %s\n' "$_C_RED" "$_C_RESET" "$1" >&2; }

die() { log_err "$1"; exit 1; }

# ---- OS detection -------------------------------------------------------
# Sets the global JARVIS_OS to "macos", "linux", or "unknown".
detect_os() {
  case "$(uname -s)" in
    Darwin) JARVIS_OS="macos" ;;
    Linux)  JARVIS_OS="linux" ;;
    *)      JARVIS_OS="unknown" ;;
  esac
  export JARVIS_OS
}

# ---- command helpers ------------------------------------------------------
have_cmd() { command -v "$1" >/dev/null 2>&1; }

require_cmd() {
  have_cmd "$1" || die "Required command '$1' not found. $2"
}

# ---- paths ----------------------------------------------------------------
# JARVIS_HOME holds everything this build creates: the OpenJarvis checkout,
# logs, generated config, and phase completion markers. Override by exporting
# JARVIS_HOME before running a script.
: "${JARVIS_HOME:=$HOME/jarvis}"
export JARVIS_HOME
export JARVIS_LOG_DIR="$JARVIS_HOME/logs"
export JARVIS_STATE_DIR="$JARVIS_HOME/state"
export JARVIS_CONFIG_DIR="$JARVIS_HOME/configs"
export JARVIS_REPO_DIR="$JARVIS_HOME/OpenJarvis"

mark_phase_done() {
  mkdir -p "$JARVIS_STATE_DIR"
  printf '%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" > "$JARVIS_STATE_DIR/$1.done"
}

phase_done() { [ -f "$JARVIS_STATE_DIR/$1.done" ]; }

require_phase_done() {
  phase_done "$1" || die "Phase '$1' has not completed yet. Run scripts/$1.sh first."
}
