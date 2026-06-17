#!/usr/bin/env bash
set -euo pipefail

python3 -m pip install flake8

echo "[ci-validate][lint] Running flake8..."
touch flake8-report.txt
python3 -m flake8 . \
  --max-line-length="${LINT_MAX_LINE_LENGTH}" \
  --exclude="${LINT_EXCLUDE_PATHS}" \
  --format='%(path)s:%(row)d:%(col)d: %(code)s %(text)s' \
  --tee --output-file=flake8-report.txt || true

echo "================================================================="
echo "[ci-validate][lint] Check completed, see Artifacts > lint-report"
echo "================================================================="
