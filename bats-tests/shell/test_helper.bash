#!/usr/bin/env bash
# Shared test helper for bats test suites. Source via: load test_helper
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
export PROJECT_ROOT

setup() {
  TEST_TEMP_DIR="$(mktemp -d)"
  export TEST_TEMP_DIR
}

teardown() {
  rm -rf "${TEST_TEMP_DIR:?}"
}

# A failed `[[ ... ]]` must abort its test. bash 5 stops at the condition under
# `set -e`, and the CI runner does the same. Older shells, notably the bash 3.2
# that ships with macOS, continue past it. A broken assertion then passes in
# silence and fails only in CI. Probe a fresh shell of the running binary and
# refuse to run when it hides that failure.
if "$BASH" -c 'set -e; [[ bats-probe == mismatch ]]; :' 2>/dev/null; then
  echo "error: ${BASH_VERSION} continues past a failed [[ ]] condition under set -e." >&2
  echo "error: a broken assertion would pass here and fail only in CI." >&2
  echo "error: run the suite with bash 5 or later:" >&2
  echo "error:   make test" >&2
  echo "error: 'make test' selects a capable bash and runs the suite under it." >&2
  return 1
fi
