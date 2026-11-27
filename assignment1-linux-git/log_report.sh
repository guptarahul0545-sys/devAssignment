#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "Usage: $(basename "$0") <log_file>"
  echo "Example: $(basename "$0") sample_access.log"
}

if [ $# -lt 1 ]; then
  echo "Error: No log file provided." >&2
  usage >&2
  exit 1
fi

LOG_FILE="$1"

if [ ! -f "$LOG_FILE" ]; then
  echo "Error: File not found: $LOG_FILE" >&2
  exit 1
fi

total_requests="$(awk 'NF > 0 { count++ } END { print count + 0 }' "$LOG_FILE")"
errors_404="$(awk 'NF > 0 && $9 == "404" { count++ } END { print count + 0 }' "$LOG_FILE")"

echo "========================================"
echo "Log Report: $LOG_FILE"
echo "========================================"
echo "Total Requests : $total_requests"
echo "404 Errors     : $errors_404"
echo ""
echo "Top 3 IP Addresses:"
awk 'NF > 0 { print $1 }' "$LOG_FILE" | sort | uniq -c | sort -nr | awk 'NR <= 3 { printf "  %d requests - %s\n", $1, $2 }'
echo "========================================"
