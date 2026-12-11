#!/usr/bin/env bash
# DE-001 test runner
# Runs on ATTACK-01. Executes the failed-then-success scenario.
# Usage: ./test-script.sh TC-01
#        ./test-script.sh TC-02

# Requires LAB_PASSWORD environment variable to be set.
# Example: LAB_PASSWORD='<lab-password>' ./test-script.sh TC-01

set -euo pipefail

TARGET="192.168.56.30"
USER="labvictim"
BAD_PREFIX="WrongPass"
GOOD_PASS="${LAB_PASSWORD:?LAB_PASSWORD environment variable must be set}"
FAILURES="${FAILURES:-8}"
LOG_DIR="${LOG_DIR:-/tmp/de-001-evidence}"
SCENARIO="${1:-TC-01}"

mkdir -p "$LOG_DIR"

run_failures() {
  echo "=== Failed attempts at $(date -u +%Y-%m-%dT%H:%M:%SZ) ==="
  for i in $(seq 1 "$FAILURES"); do
    TS=$(date -u +%Y-%m-%dT%H:%M:%SZ)
    echo "--- attempt $i at $TS ---"
    set +e
    smbclient -U "${USER}%${BAD_PREFIX}!$i" "//${TARGET}/IPC\$" -c 'exit' 2>&1
    rc=$?
    set -e
    sleep 3
  done
}

run_success() {
  echo "=== Successful attempt at $(date -u +%Y-%m-%dT%H:%M:%SZ) ==="
  smbclient -U "${USER}%${GOOD_PASS}" "//${TARGET}/IPC\$" -c 'exit' 2>&1 | head -3
}

case "$SCENARIO" in
  TC-01)
    echo "TC-01: failures then success"
    run_failures
    sleep 5
    run_success
    ;;
  TC-02)
    echo "TC-02: failures only, no success"
    run_failures
    ;;
  TC-03)
    echo "TC-03: success only, no prior failures"
    run_success
    ;;
  *)
    echo "Unknown scenario: $SCENARIO"
    exit 1
    ;;
esac

echo "=== Scenario $SCENARIO complete at $(date -u +%Y-%m-%dT%H:%M:%SZ) ==="