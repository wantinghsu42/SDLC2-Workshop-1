#!/usr/bin/env bash
set -euo pipefail

VALID_TYPES='^(feat!?|fix|perf|refactor|docs|test|chore)(\([^)]+\))?: .+'
FAILED=0

# PR 情境
if [[ -n "${SYSTEM_PULLREQUEST_SOURCEBRANCH:-}" ]]; then
  echo "[ci-validate][commit] PR mode detected"

  TARGET="${SYSTEM_PULLREQUEST_TARGETBRANCH#refs/heads/}"
  git fetch origin "${TARGET}" --depth=50 || true

  MERGE_BASE=$(git merge-base HEAD "origin/${TARGET}" 2>/dev/null || true)

  if [[ -z "${MERGE_BASE}" ]]; then
    echo "##vso[task.logissue type=error]Cannot determine merge base"
    exit 1
  fi

  COMMITS=$(git log "${MERGE_BASE}..HEAD" --pretty=format:"%H %s" --no-merges)

else
  echo "[ci-validate][commit] CI mode detected"

  BRANCH="${BUILD_SOURCEBRANCH#refs/heads/}"
  git fetch origin "${BRANCH}" --depth=50 || true

  REMOTE_REF="origin/${BRANCH}"

  # 在 script 內直接算 BEFORE_SHA
  BEFORE_SHA=$(git rev-parse "${REMOTE_REF}^1" 2>/dev/null || echo "")

  if [[ -n "${BEFORE_SHA}" && "${BEFORE_SHA}" != "0000000000000000000000000000000000000000" ]]; then
    echo "[ci-validate][commit] Using BEFORE_SHA: ${BEFORE_SHA:0:7}"
    COMMITS=$(git log "${BEFORE_SHA}..HEAD" --pretty=format:"%H %s" --no-merges)
  else
    MERGE_BASE=$(git merge-base HEAD "${REMOTE_REF}" 2>/dev/null || true)

    if [[ -n "${MERGE_BASE}" && "${MERGE_BASE}" != "$(git rev-parse HEAD)" ]]; then
      echo "[ci-validate][commit] Using merge-base fallback: ${MERGE_BASE:0:7}"
      COMMITS=$(git log "${MERGE_BASE}..HEAD" --pretty=format:"%H %s" --no-merges)
    else
      echo "[ci-validate][commit] New branch or identical HEAD, checking HEAD only"
      COMMITS=$(git log "HEAD~1..HEAD" --pretty=format:"%H %s" --no-merges)
    fi
  fi
fi

if [[ -z "${COMMITS}" ]]; then
  echo "[ci-validate][commit] No new commits to check"
  exit 0
fi

while IFS= read -r line; do
  SHA="${line%% *}"
  MSG="${line#* }"

  if echo "${MSG}" | grep -Eq "${VALID_TYPES}"; then
    echo "  ✓ ${SHA:0:7}  ${MSG}"
  else
    echo "##vso[task.logissue type=error][ci-validate][commit] Invalid format — ${SHA:0:7}: ${MSG}"
    FAILED=1
  fi
done <<< "${COMMITS}"

if [[ "${FAILED}" -eq 1 ]]; then
  echo "##vso[task.logissue type=error][ci-validate][commit] commits Non-compliant"
  echo "[ci-validate][commit] Allowed type: feat | feat! | fix | perf | refactor | docs | test | chore"
  exit 1
fi

echo "==================================================="
echo "[ci-validate][commit] All commit messages are valid"
echo "==================================================="
