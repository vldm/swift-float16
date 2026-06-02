#!/usr/bin/env bash
# Shared build+run helper (sourced, not executed directly).

# Verbose swiftc lines, commands, paths: DEBUG=1 (also: true, yes).
_runner_debug() {
  case "${DEBUG:-}" in
    1 | true | yes | TRUE | YES) return 0 ;;
    *) return 1 ;;
  esac
}

_runner_note() {
  if _runner_debug; then
    echo "$@"
  fi
}

_print_cmd() {
  local parts=("$@")
  printf '+'
  printf ' %q' "${parts[@]}"
  printf '\n'
}

_show_build_errors() {
  local build_log="$1"
  if grep -qE '(^|[[:space:]])error:' "${build_log}" 2>/dev/null; then
    grep -E '(^|[[:space:]])error:' "${build_log}" || true
  else
    tail -20 "${build_log}" 2>/dev/null || true
  fi
}

run_case() {
  local label="$1"
  local build_path="$2"
  shift 2
  local -a extra_flags=("$@")

  local -a build_cmd=(swift build -c release --build-path "${build_path}")
  if _runner_debug; then
    build_cmd=(swift build -v -c release --build-path "${build_path}")
  fi
  if ((${#extra_flags[@]})); then
    build_cmd+=("${extra_flags[@]}")
  fi

  echo "=== ${label} ==="
  _runner_note "cwd:       $(pwd)"
  _runner_note "build-path: ${build_path}"
  if ((${#extra_flags[@]})); then
    _runner_note "extra flags:"
    if _runner_debug; then
      local f
      for f in "${extra_flags[@]}"; do
        echo "  ${f}"
      done
    fi
  fi

  if _runner_debug; then
    echo "--- BUILD ---"
    _print_cmd "${build_cmd[@]}"
    echo
  else
    echo "build: $(printf '%q ' "${build_cmd[@]}")"
  fi

  local build_log
  build_log="$(mktemp)"
  local build_ok=0
  if _runner_debug; then
    if "${build_cmd[@]}" 2>&1 | tee "${build_log}"; then
      build_ok=1
    fi
  else
    if "${build_cmd[@]}" >"${build_log}" 2>&1; then
      build_ok=1
    fi
  fi

  if [[ "${build_ok}" -eq 0 ]]; then
    echo ">>> FAILED AT: BUILD"
    _runner_note "    Command: $(printf '%q ' "${build_cmd[@]}")"
    if _runner_debug; then
      echo "    Log:     ${build_log}"
    else
      _show_build_errors "${build_log}"
    fi
    if grep -q "SSE register return with SSE disabled" "${build_log}" 2>/dev/null; then
      echo "    Reason:  swiftc rejected Float16 ABI (half returns in XMM) with -mno-sse2"
    elif grep -qE "could not find module.*for target '(i[56]86|i386)" "${build_log}" 2>/dev/null; then
      echo "    Reason:  no 32-bit Linux Swift SDK in this toolchain"
    elif grep -q "unknown target triple" "${build_log}" 2>/dev/null; then
      echo "    Reason:  unsupported --triple"
    fi
    echo "    (RUN skipped — no binary)"
    rm -f "${build_log}"
    echo
    return 1
  fi
  rm -f "${build_log}"
  _runner_note ">>> BUILD: OK"
  _runner_note ""

  local bin
  bin="$(find "${build_path}" -name Float16SmokeTest -type f -perm -111 2>/dev/null | head -1)"
  if [[ -z "${bin}" || ! -x "${bin}" ]]; then
    echo ">>> FAILED AT: LOCATE"
    _runner_note "    Expected Float16SmokeTest under: ${build_path}"
    if _runner_debug; then
      find "${build_path}" -type f 2>/dev/null | head -20 || true
    fi
    echo
    return 1
  fi
  local bin_abs
  bin_abs="$(cd "$(dirname "${bin}")" && pwd)/$(basename "${bin}")"
  _runner_note "--- RUN ---"
  _runner_note "binary: ${bin_abs}"
  if _runner_debug && command -v file >/dev/null 2>&1; then
    echo "file(1): $(file -b "${bin_abs}")"
  fi
  if _runner_debug; then
    _print_cmd "${bin_abs}"
    echo
  fi

  if "${bin_abs}"; then
    _runner_note ">>> RUN: OK"
    echo "RESULT: TESTS PASSED"
    echo
    return 0
  else
    local code=$?
    echo ">>> FAILED AT: RUN (exit ${code})"
    _runner_note "    Command: ${bin_abs}"
    echo "RESULT: TESTS FAILED"
    echo
    return "${code}"
  fi
}
