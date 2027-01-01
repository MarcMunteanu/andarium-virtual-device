#!/usr/bin/env bash
# collect_boot_report.sh
# Safely collects a read-only diagnostic report from a connected Android device via ADB.
# No root required. Makes zero modifications to the device or its partitions.

set -euo pipefail

SERIAL=""
OUT_DIR="./reports"
LOGCAT_LINES=500

usage() {
  cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Collects a read-only boot & runtime diagnostic report via ADB for GitHub Issues.

Options:
  -s, --serial SERIAL   Target a specific ADB device serial
  -o, --out DIR         Output directory for the report (default: ./reports)
  -n, --lines N         Number of recent logcat lines to capture (default: 500)
  -h, --help            Show this help message and exit
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -s|--serial)
      SERIAL="${2:?Error: --serial requires a value}"
      shift 2
      ;;
    -o|--out)
      OUT_DIR="${2:?Error: --out requires a directory path}"
      shift 2
      ;;
    -n|--lines)
      LOGCAT_LINES="${2:?Error: --lines requires a positive integer}"
      if ! [[ "$LOGCAT_LINES" =~ ^[0-9]+$ ]] || [[ "$LOGCAT_LINES" -le 0 ]]; then
        echo "Error: --lines must be a positive integer." >&2
        exit 1
      fi
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Error: Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if ! command -v adb >/dev/null 2>&1; then
  echo "Error: 'adb' not found in PATH. Please install Android Platform Tools." >&2
  exit 1
fi

ADB=(adb)
if [[ -n "$SERIAL" ]]; then
  ADB+=(-s "$SERIAL")
fi

# Verify a single reachable device is selected
DEVICE_STATE="$("${ADB[@]}" get-state 2>/dev/null || true)"
if [[ "$DEVICE_STATE" != "device" ]]; then
  echo "Error: No ready ADB device found (state: '${DEVICE_STATE:-none}')." >&2
  echo "Check USB debugging and run 'adb devices' (use -s <SERIAL> if multiple devices are attached)." >&2
  exit 1
fi

mkdir -p "$OUT_DIR"
TIMESTAMP="$(date -u +%Y%m%dT%H%M%SZ)"
REPORT_FILE="${OUT_DIR}/boot_report_${TIMESTAMP}.txt"

run_section() {
  local title="$1"
  shift
  {
    echo ""
    echo "================================================================"
    echo "$title"
    echo "================================================================"
    "$@" 2>&1 || echo "[unavailable or permission denied]"
  } >> "$REPORT_FILE"
}

echo "Collecting read-only boot report to ${REPORT_FILE}..."

cat > "$REPORT_FILE" <<EOF
Andarium Virtual Device — Diagnostic Boot Report
Generated (UTC): $(date -u +%Y-%m-%dT%H:%M:%SZ)
Note: Review and redact any sensitive info before posting publicly.
EOF

run_section "DEVICE & BUILD PROPERTIES (SUBSET)" \
  "${ADB[@]}" shell '
    for p in \
      ro.product.manufacturer \
      ro.product.model \
      ro.product.device \
      ro.hardware \
      ro.board.platform \
      ro.build.version.release \
      ro.build.version.sdk \
      ro.build.version.security_patch \
      ro.build.display.id \
      ro.boot.verifiedbootstate \
      ro.boot.flash.locked; do
      printf "%s=%s\n" "$p" "$(getprop "$p")"
    done
  '

run_section "KERNEL VERSION" \
  "${ADB[@]}" shell 'uname -a; echo "---"; cat /proc/version'

run_section "MEMORY SUMMARY (/proc/meminfo top)" \
  "${ADB[@]}" shell 'head -n 25 /proc/meminfo'

run_section "DUMPSYS MEMINFO (summary)" \
  "${ADB[@]}" shell 'dumpsys meminfo -s 2>/dev/null | head -n 45 || dumpsys meminfo | head -n 45'

run_section "DUMPSYS SURFACEFLINGER (summary)" \
  "${ADB[@]}" shell 'dumpsys SurfaceFlinger | head -n 120'

run_section "LOGCAT (last ${LOGCAT_LINES} lines)" \
  "${ADB[@]}" logcat -d -t "$LOGCAT_LINES" -v time

echo "Done. Report saved to: ${REPORT_FILE}"
