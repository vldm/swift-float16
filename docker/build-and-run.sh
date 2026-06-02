#!/usr/bin/env bash
# Build and run smoke test in Docker.
# Usage: build-and-run.sh [all|sse2|no-sse2|i686|i586]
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

# 32-bit Linux GNU triple (i586 ≈ Pentium, i686 ≈ Pentium Pro; Swift/LLVM use these names).
readonly LINUX32_TRIPLE_I686="${SWIFT_LINUX32_TRIPLE:-i686-unknown-linux-gnu}"
readonly LINUX32_TRIPLE_I586="i586-unknown-linux-gnu"

MODE="${1:-all}"
OVERALL=0

_runner_note "=== docker: linux ($(uname -m)) ==="
_runner_note "$(uname -m)"
_runner_note "$(swift --version | head -1)"
_runner_note ""

run_sse2() {
  if ! run_case "x86_64 WITH SSE2" ".build-sse2"; then
    OVERALL=1
    return 1
  fi
  return 0
}

run_no_sse2() {
  _runner_note "Note: -mno-sse2 often fails at BUILD on x86_64 (Float16 / XMM ABI)."
  _runner_note ""
  if ! run_case "x86_64 WITHOUT SSE2 (-mno-sse2)" ".build-no-sse2" "${NO_SSE[@]}"; then
    _runner_note "(no-sse2: informational)"
    _runner_note ""
    return 1
  fi
  return 0
}

run_linux32() {
  local triple="$1"
  local build_path="$2"
  _runner_note "32-bit: --triple ${triple} (override: SWIFT_LINUX32_TRIPLE)"
  _runner_note "Official swift image has no i686/i586 SDK — expect BUILD fail."
  _runner_note ""
  if ! run_case "linux 32-bit (${triple})" "${build_path}" --triple "${triple}"; then
    _runner_note "(linux32: informational)"
    _runner_note ""
    return 1
  fi
  return 0
}

run_i686() {
  run_linux32 "${LINUX32_TRIPLE_I686}" ".build-i686"
}

run_i586() {
  run_linux32 "${LINUX32_TRIPLE_I586}" ".build-i586"
}

case "${MODE}" in
  all)
    run_sse2 || true
    run_no_sse2 || true
    run_i686 || true
    echo "========================================"
    echo "  Summary"
    echo "========================================"
    if [[ "${OVERALL}" -eq 0 ]]; then
      echo "SSE2 run: OK (this is the required result)"
    else
      echo "SSE2 run: FAILED (exit 1)"
    fi
    echo "no-SSE2 / linux32: informational (see sections above)"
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
  i686)
    run_i686
    exit 0
    ;;
  i586)
    run_i586
    exit 0
    ;;
  *)
    echo "usage: build-and-run.sh [all|sse2|no-sse2|i686|i586]" >&2
    exit 2
    ;;
esac
