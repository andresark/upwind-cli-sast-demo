#!/usr/bin/env bash
# Pull-request gate flags from the docs:
#   --pr-id
#   --enforce-block-policy
# A SAST block verdict fails the command only when both are set, a SAST
# enforcement rule applies, and the scan covered the whole repository.
#
# --main-branch is the documented way to name the branch used for comparison.
# CLI help: with --main-branch, --scan-sast findings are compared against the
# latest CLI scan of that branch.
#
# Usage:
#   PR_ID=12 MAIN_BRANCH=main ./scripts/scan-pr-gate.sh
set -euo pipefail
source "$(cd "$(dirname "$0")" && pwd)/common.sh"

need_cli
need_creds
prepare_out

if [[ -z "${PR_ID:-}" ]]; then
  echo "Set PR_ID to the pull request number."
  exit 1
fi

MAIN_BRANCH="${MAIN_BRANCH:-main}"
cd "${ROOT}"
JSON_PATH="${OUT_DIR}/sast-pr-${PR_ID}.json"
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
  --main-branch="${MAIN_BRANCH}" \
  --pr-id="${PR_ID}" \
  --enforce-block-policy \
  --source="${SCAN_SOURCE:-CUSTOM_CI}" \
  --upwind-client-id="${UPWIND_CLIENT_ID}" \
  --upwind-client-secret="${UPWIND_CLIENT_SECRET}" \
  ${URI_ARG}

echo
echo "If a SAST enforcement rule applies, the report ends with the rule verdict."
echo "With --pr-id and --enforce-block-policy, a block verdict fails the command."
echo "SAST has no default enforcement rule. Create one under Governance → Code management → Enforcement rules."
