#!/usr/bin/env bash
# Full-repository SAST scan. Matches the documented local source-tree command,
# plus --scan-sast.
# https://docs.upwind.io/code/cli/scanning-files#scanning-source-code-for-vulnerabilities
set -euo pipefail
source "$(cd "$(dirname "$0")" && pwd)/common.sh"

need_cli
need_creds
prepare_out

cd "${ROOT}"

URI_ARG="$(uri_args || true)"

# Always pass --filename. Omitting it scans the current directory silently.
# shellcheck disable=SC2086
"${CLI}" file --filename=. \
  --scan-sast \
  --repository="$(repo_url)" \
  --branch="$(current_branch)" \
  --commit-sha="$(current_sha)" \
  --initiator="$(initiator)" \
  --upwind-client-id="${UPWIND_CLIENT_ID}" \
  --upwind-client-secret="${UPWIND_CLIENT_SECRET}" \
  ${URI_ARG}

echo
echo "Look for a SAST Scan section: location, rule, CWE, severity, and a Note column."
echo "Console: Code focus → Code scans & builds → open the scan → SAST tab."
echo "Docs also name the same page Findings → Scans."
