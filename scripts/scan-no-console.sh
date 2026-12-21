#!/usr/bin/env bash
# Scan without recording the result in the Upwind Console.
# Docs: --no-console. For --scan-sast, findings are printed and written to
# --output-sast-json, and nothing is sent. There is no verdict.
# Do not combine --no-console with --enforce-block-policy.
set -euo pipefail
source "$(cd "$(dirname "$0")" && pwd)/common.sh"

need_cli
need_creds
prepare_out

cd "${ROOT}"
JSON_PATH="${OUT_DIR}/sast-results-no-console.json"
rm -f "${JSON_PATH}"

URI_ARG="$(uri_args || true)"

# shellcheck disable=SC2086
"${CLI}" file --filename=. \
  --scan-sast \
  --no-console \
  --output-sast-json="${JSON_PATH}" \
  --repository="$(repo_url)" \
  --branch="$(current_branch)" \
  --upwind-client-id="${UPWIND_CLIENT_ID}" \
  --upwind-client-secret="${UPWIND_CLIENT_SECRET}" \
  ${URI_ARG}

echo
echo "This scan should not appear in the console."
echo "SAST JSON (local only): ${JSON_PATH}"
echo "--no-console is available from CLI version v3.33.0."
