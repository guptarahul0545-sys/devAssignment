#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TODAY="$(date +%Y-%m-%d)"
OUTPUT_FILE="${SCRIPT_DIR}/sysinfo_${TODAY}.log"

print_memory_usage() {
  if command -v free >/dev/null 2>&1; then
    free -h
  elif [ "$(uname -s)" = "Darwin" ]; then
    local total_bytes page_size
    total_bytes="$(sysctl -n hw.memsize)"
    page_size="$(vm_stat | awk '/page size of/ {print $8}')"
    vm_stat | awk -v total="$total_bytes" -v ps="$page_size" '
      /Pages active:/ { gsub(/\./, "", $3); active = $3 }
      /Pages wired down:/ { gsub(/\./, "", $4); wired = $4 }
      /Pages occupied by compressor:/ { gsub(/\./, "", $5); compressed = $5 }
      /Pages free:/ { gsub(/\./, "", $3); free_pages = $3 }
      END {
        used_bytes = (active + wired + compressed) * ps
        free_bytes = total - used_bytes
        printf "Total: %.2f GiB | Used: %.2f GiB | Free: %.2f GiB\n",
          total / 1073741824, used_bytes / 1073741824, free_bytes / 1073741824
      }'
  else
    echo "Memory usage command not available on this OS."
  fi
}

print_top_processes() {
  if [ "$(uname -s)" = "Darwin" ]; then
    ps -amcwwwxo pid,user,%mem,%cpu,comm | awk 'NR <= 6 { print }'
  else
    ps -eo pid,user,%mem,%cpu,comm --sort=-%mem | awk 'NR <= 6 { print }'
  fi
}

collect_sysinfo() {
  echo "========================================"
  echo "System Information Report"
  echo "========================================"
  echo "Hostname       : $(hostname)"
  echo "Date & Time    : $(date '+%Y-%m-%d %H:%M:%S %Z')"
  echo "Logged-in User : $(whoami)"
  echo ""
  echo "--- Disk Usage (/) ---"
  df -h /
  echo ""
  echo "--- Memory Usage ---"
  print_memory_usage
  echo ""
  echo "--- Top 5 Processes by Memory ---"
  print_top_processes
  echo "========================================"
}

collect_sysinfo | tee -a "$OUTPUT_FILE"
echo "Saved report to: $OUTPUT_FILE"
