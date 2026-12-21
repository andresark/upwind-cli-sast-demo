#!/usr/bin/env bash
# Write SAST results to their own JSON file with --output-sast-json.
set -euo pipefail
source "$(cd "$(dirname "$0")" && pwd)/common.sh"

need_cli
need_creds
prepare_out

cd "${ROOT}"
JSON_PATH="${OUT_DIR}/sast-results.json"
rm -f "${JSON_PATH}"

URI_ARG="$(uri_args || true)"

# shellcheck disable=SC2086
"${CLI}" file --filename=. \
  --scan-sast \
  --output-sast-json="${JSON_PATH}" \
  --repository="$(repo_url)" \
  --branch="$(current_branch)" \
  --commit-sha="$(current_sha)" \
  --initiator="$(initiator)" \
  --upwind-client-id="${UPWIND_CLIENT_ID}" \
  --upwind-client-secret="${UPWIND_CLIENT_SECRET}" \
  ${URI_ARG}

echo
echo "SAST JSON written to ${JSON_PATH}"
echo "That file is separate from --output-json. Secret values in findings are masked."
echo "Do not commit scan-output/. A fabricated example is in fixtures/sample-sast-results.json."
