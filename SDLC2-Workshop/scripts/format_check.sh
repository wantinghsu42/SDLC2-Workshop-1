#!/usr/bin/env bash
set -euo pipefail

python3 -m pip install black isort

touch format-report.txt

echo "--- black ---"
black --check --diff . 2>&1 | tee format-report.txt || true

echo "--- isort ---"
isort --check-only --diff . 2>&1 | tee -a format-report.txt || true

echo "##vso[task.logissue][ci-validate][format] Check completed, see Artifacts > format-report"

echo "===================================================================="
echo "[ci-validate][format] Check completed, see Artifacts > format-report"
echo "===================================================================="
