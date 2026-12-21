#!/usr/bin/env bash
# Shared helpers for the demo scan scripts.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CLI="${ROOT}/.tools/shiftleft"
OUT_DIR="${ROOT}/scan-output"

need_cli() {
  if [[ ! -x "${CLI}" ]]; then
    echo "Upwind CLI not found at ${CLI}"
    echo "Run: make install-cli"
    exit 1
  fi
}

need_creds() {
  if [[ -z "${UPWIND_CLIENT_ID:-}" || -z "${UPWIND_CLIENT_SECRET:-}" ]]; then
    echo "Set UPWIND_CLIENT_ID and UPWIND_CLIENT_SECRET."
    echo "Docs pass them as --upwind-client-id and --upwind-client-secret."
    echo "Create a Sensor credential: https://docs.upwind.io/settings/credentials"
    exit 1
  fi
}

repo_url() {
  if git -C "${ROOT}" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    local remote
    remote="$(git -C "${ROOT}" remote get-url origin 2>/dev/null || true)"
    if [[ -n "${remote}" ]]; then
      # Normalize git@github.com:owner/repo.git to an https URL.
      remote="${remote%.git}"
      remote="${remote/git@github.com:/https://github.com/}"
      printf '%s\n' "${remote}"
      return
    fi
  fi
  printf '%s\n' "upwind-cli-sast-demo"
}

current_branch() {
  git -C "${ROOT}" rev-parse --abbrev-ref HEAD 2>/dev/null || printf 'unspecified\n'
}

current_sha() {
  git -C "${ROOT}" rev-parse HEAD 2>/dev/null || printf 'unspecified\n'
}

initiator() {
  git -C "${ROOT}" config user.email 2>/dev/null || printf 'unspecified\n'
}

uri_args() {
  if [[ -n "${UPWIND_URI:-}" ]]; then
    printf '%s\n' "--upwind-uri=${UPWIND_URI}"
  fi
}

prepare_out() {
  mkdir -p "${OUT_DIR}"
}
