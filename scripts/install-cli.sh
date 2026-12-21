#!/usr/bin/env bash
# Download the public Upwind CLI binary as documented:
# https://docs.upwind.io/code/cli/overview
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST_DIR="${ROOT}/.tools"
DEST="${DEST_DIR}/shiftleft"

OS="$(uname -s | tr '[:upper:]' '[:lower:]')"
ARCH="$([ "$(uname -m)" = "x86_64" ] && echo amd64 || echo arm64)"

if [[ "${OS}" != "darwin" && "${OS}" != "linux" ]]; then
  echo "This demo installs the documented macOS and Linux builds."
  echo "Official docs list Linux and macOS (amd64, arm64)."
  echo "A Windows CLI build is coming next."
  exit 1
fi

mkdir -p "${DEST_DIR}"
curl -fsS -L "https://releases.upwind.io/shiftleft/stable/${OS}/${ARCH}/shiftleft-${OS}-${ARCH}" \
  -o "${DEST}"
chmod +x "${DEST}"

if [[ "${OS}" == "darwin" ]]; then
  xattr -d com.apple.quarantine "${DEST}" 2>/dev/null || true
fi

"${DEST}" version
echo "Installed ${DEST}"
