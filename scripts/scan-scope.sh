#!/usr/bin/env bash
# Compare a full-repo scan with a subdirectory scan and an --exclude-paths scan.
# Docs: only a complete scan of the whole repository gets a SAST verdict.
# A subdirectory, --exclude-paths, or a partial scan gets none, so SAST cannot
# fail the command.
set -euo pipefail
source "$(cd "$(dirname "$0")" && pwd)/common.sh"

need_cli
need_creds
prepare_out

cd "${ROOT}"
URI_ARG="$(uri_args || true)"

echo "=== 1. Full repository (--filename=.) ==="
# shellcheck disable=SC2086
"${CLI}" file --filename=. \
  --scan-sast \
  --output-sast-json="${OUT_DIR}/sast-full.json" \
  --repository="$(repo_url)" \
  --branch="$(current_branch)" \
  --commit-sha="$(current_sha)" \
  --initiator="$(initiator)" \
  --upwind-client-id="${UPWIND_CLIENT_ID}" \
  --upwind-client-secret="${UPWIND_CLIENT_SECRET}" \
  ${URI_ARG}

echo
echo "=== 2. Subdirectory (--filename=./src) ==="
echo "Expect findings for that subtree, and no SAST verdict."
# shellcheck disable=SC2086
"${CLI}" file --filename=./src \
  --scan-sast \
  --output-sast-json="${OUT_DIR}/sast-subdir.json" \
  --repository="$(repo_url)" \
  --branch="$(current_branch)" \
  --commit-sha="$(current_sha)" \
  --initiator="$(initiator)" \
  --upwind-client-id="${UPWIND_CLIENT_ID}" \
  --upwind-client-secret="${UPWIND_CLIENT_SECRET}" \
  ${URI_ARG}

echo
echo "=== 3. Whole repo with --exclude-paths=tests ==="
echo "Expect no SAST verdict, because exclusions make the scan incomplete for enforcement."
# shellcheck disable=SC2086
"${CLI}" file --filename=. \
  --scan-sast \
  --exclude-paths="tests" \
  --output-sast-json="${OUT_DIR}/sast-exclude.json" \
  --repository="$(repo_url)" \
  --branch="$(current_branch)" \
  --commit-sha="$(current_sha)" \
  --initiator="$(initiator)" \
  --upwind-client-id="${UPWIND_CLIENT_ID}" \
  --upwind-client-secret="${UPWIND_CLIENT_SECRET}" \
  ${URI_ARG}

echo
echo "Compare the three reports. Only the full-repo scan can end with a SAST rule verdict."
echo "JSON complete field: true only when the scan covered the whole directory without errors."
