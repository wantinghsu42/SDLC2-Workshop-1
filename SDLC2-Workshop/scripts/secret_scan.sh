#!/usr/bin/env bash
set -euo pipefail

echo "[ci-validate][secret-scan] Installing dependencies..."

apt-get update -qq && apt-get install -y -qq git

python3 -m ensurepip --upgrade 2>/dev/null || true
python3 -m pip install detect-secrets

echo "[ci-validate][secret-scan] Scanning for secrets..."

echo "[ci-build][secret-scan] exclude files: ${SECRET_EXCLUDE_FILES:-}"
echo "[ci-build][secret-scan] secret scan path: ${SECRET_SCAN_ANALYSE}"

EXCLUDE_ARGS=()
IFS=',' read -ra PATTERNS <<< "${SECRET_EXCLUDE_FILES:-}"
for pattern in "${PATTERNS[@]}"; do
  EXCLUDE_ARGS+=(--exclude-files "$pattern")
done

python3 -m detect_secrets scan "${EXCLUDE_ARGS[@]}" > .secrets.baseline

echo "[ci-validate][secret-scan] Analysing results..."
python3 "$(dirname "$0")${SECRET_SCAN_ANALYSE}"
