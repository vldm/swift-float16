#!/usr/bin/env bash
# Shared build+run helper (sourced, not executed directly).

# Print a copy-pasteable command line.
_print_cmd() {
  local parts=("$@")
  printf '+'
  printf ' %q' "${parts[@]}"
  printf '\n'
}

run_case() {
  local label="$1"
  local build_path="$2"
  shift 2
  local -a extra_flags=("$@")

  local -a build_cmd=(
    swift build -v -c release
    --build-path "${build_path}"
  )
  if ((${#extra_flags[@]})); then
    build_cmd+=("${extra_flags[@]}")
  fi

  echo "========================================"
  echo "  ${label}"
  echo "========================================"
  echo "cwd:      $(pwd)"
  echo "build-path: ${build_path}"
  if ((${#extra_flags[@]})); then
    echo "extra flags (passed to swift as -Xcc / -Xlinker, forwarded to clang/swiftc):"
    local f
    for f in "${extra_flags[@]}"; do
      echo "  ${f}"
    done
  else
    echo "extra flags: (none — toolchain default, SSE2 allowed on x86_64)"
  fi
  echo

  echo "--- BUILD (swift build -v prints each swiftc/clang invocation) ---"
  _print_cmd "${build_cmd[@]}"
  echo

  local build_log
  build_log="$(mktemp)"
  if ! "${build_cmd[@]}" 2>&1 | tee "${build_log}"; then
    echo
    echo ">>> FAILED AT: BUILD"
    echo "    Command: $(printf '%q ' "${build_cmd[@]}")"
    echo "    Log:     ${build_log} (also printed above)"
    if grep -q "SSE register return with SSE disabled" "${build_log}" 2>/dev/null; then
      echo "    Reason:  swiftc rejected Float16 ABI (half returns in XMM) with -mno-sse2"
      echo "    File:    see error: line above (often UninlinableOps.swift addFloat16)"
    fi
    echo "    (binary was NOT produced — RUN step skipped)"
    echo
    rm -f "${build_log}"
    return 1
  fi
  rm -f "${build_log}"
  echo
  echo ">>> BUILD: OK"
  echo

  echo "--- LOCATE binary ---"
  local bin
  bin="$(find "${build_path}" -name Float16SmokeTest -type f -perm -111 2>/dev/null | head -1)"
  if [[ -z "${bin}" || ! -x "${bin}" ]]; then
    echo ">>> FAILED AT: LOCATE (after successful swift build)"
    echo "    Expected executable named Float16SmokeTest under: ${build_path}"
    find "${build_path}" -type f 2>/dev/null | head -20 || true
    echo
    return 1
  fi
  local bin_abs
  bin_abs="$(cd "$(dirname "${bin}")" && pwd)/$(basename "${bin}")"
  echo "found:    ${bin}"
  echo "absolute: ${bin_abs}"
  if command -v file >/dev/null 2>&1; then
    echo "file(1):  $(file -b "${bin_abs}")"
  fi
  echo

  echo "--- RUN (execute smoke test binary) ---"
  _print_cmd "${bin_abs}"
  echo

  if "${bin_abs}"; then
    echo
    echo ">>> RUN: OK (exit 0)"
    echo "RESULT: TESTS PASSED"
    echo
    return 0
  else
    local code=$?
    echo
    echo ">>> FAILED AT: RUN"
    echo "    Command: ${bin_abs}"
    echo "    Exit:    ${code}"
    echo "RESULT: TESTS FAILED"
    echo
    return "${code}"
  fi
}
