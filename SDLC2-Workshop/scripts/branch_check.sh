#!/usr/bin/env bash
set -euo pipefail

if [[ -n "${SYSTEM_PULLREQUEST_SOURCEBRANCH:-}" ]]; then
  RAW_BRANCH="${SYSTEM_PULLREQUEST_SOURCEBRANCH}"
else
  RAW_BRANCH="${BUILD_SOURCEBRANCH}"
fi

BRANCH="${RAW_BRANCH#refs/heads/}"

echo "[ci-validate][branch] RAW_BRANCH=${RAW_BRANCH}"
echo "[ci-validate][branch] BRANCH=${BRANCH}"

# Teams should adjust according to the branch naming conventions.
# When making changes, ensure the "Allowed format" message below is updated accordingly.
ALLOWED="^(main|develop|feature/.+|hotfix/v.+|release/v.+)$"
ALLOWED_DESC="main | develop | feature/* | hotfix/v* | release/v*"

if echo "${BRANCH}" | grep -Eq "${ALLOWED}"; then
  echo "[ci-validate][branch] Compliant: ${BRANCH}"
else
  echo "##vso[task.logissue type=error][ci-validate][branch] Non-compliant: ${BRANCH}"
  echo "##vso[task.logissue type=error][ci-validate][branch] Allowed format: ${ALLOWED_DESC}"
  exit 1
fi
