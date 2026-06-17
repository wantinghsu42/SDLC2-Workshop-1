#!/usr/bin/env bash
set -euo pipefail

pip install -r requirements.txt
pip install pytest pytest-cov

pytest tests \
  --junitxml=test-results.xml \
  --cov=. \
  --cov-report=xml:coverage.xml \
  --cov-report=term-missing \
  --cov-fail-under="${COVERAGE_THRESHOLD}" || true

echo "================================================================================"
echo "[ci-validate][test] test completed（Advisory，threshold: ${COVERAGE_THRESHOLD}%）"
echo "================================================================================"
