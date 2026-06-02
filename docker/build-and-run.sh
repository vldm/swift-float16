#!/usr/bin/env bash
# Build and run smoke test in Docker. Usage: build-and-run.sh [all|sse2|no-sse2]
set -euo pipefail

cd /src
# shellcheck source=docker/run-case.sh
source /src/docker/run-case.sh

readonly NO_SSE=(
  -Xcc -mno-sse
  -Xcc -mno-sse2
  -Xcc -mno-sse3
  -Xcc -mno-ssse3
  -Xlinker -mno-sse
  -Xlinker -mno-sse2
)

MODE="${1:-all}"
OVERALL=0

echo "=== docker: linux x86_64 ==="
uname -m
swift --version | head -1
echo

run_sse2() {
  if ! run_case "x86_64 WITH SSE2" ".build-sse2"; then
    OVERALL=1
    return 1
  fi
  return 0
}

run_no_sse2() {
  echo "Compiler constraint: -mno-sse2 disables XMM; Swift Float16 on x86_64 may fail at swiftc (BUILD), not at RUN."
  echo
  if ! run_case "x86_64 WITHOUT SSE2 (-mno-sse2)" ".build-no-sse2" "${NO_SSE[@]}"; then
    echo "(no-sse2: informational — compare with WITH SSE2 section; BUILD failure is expected on x86_64)"
    echo
    return 1
  fi
  return 0
}

case "${MODE}" in
  all)
    run_sse2 || true
    run_no_sse2 || true
    echo "========================================"
    echo "  Summary"
    echo "========================================"
    if [[ "${OVERALL}" -eq 0 ]]; then
      echo "SSE2 run: OK (this is the required result)"
    else
      echo "SSE2 run: FAILED (exit 1)"
    fi
    echo
    exit "${OVERALL}"
    ;;
  sse2)
    run_sse2
    exit "${OVERALL}"
    ;;
  no-sse2)
    run_no_sse2
    exit 0
    ;;
  *)
    echo "usage: build-and-run.sh [all|sse2|no-sse2]" >&2
    exit 2
    ;;
esac
