# Assignment 1: Linux Shell Scripting and Git

This project contains two executable Bash scripts for system monitoring and web access log analysis.

## Files

- `sysinfo.sh` — Prints hostname, current date and time, logged-in user, `/` disk usage, memory usage, and the top 5 processes by memory. Also saves the report to a daily file named `sysinfo_YYYY-MM-DD.log` (bonus).
- `log_report.sh` — Takes a log file path as an argument and prints total requests, total `404` errors, and the top 3 IP addresses. Prints a usage message if no file argument is passed (bonus).
- `sample_access.log` — Sample access log for testing `log_report.sh`.

## Setup

Make both scripts executable (already set in the repository):

```bash
chmod +x sysinfo.sh log_report.sh
```

## Usage

### 1. System Information (`sysinfo.sh`)

```bash
./sysinfo.sh
```

Supports both Linux (`free -h`, `ps --sort=-%mem`) and macOS (`vm_stat`/`sysctl`, `ps -amcwwwxo`).

#### Sample Output

```text
========================================
System Information Report
========================================
Hostname       : Rahuls-MacBook-Air-2.local
Date & Time    : 2026-11-27 18:26:30 IST
Logged-in User : rahulgupta

--- Disk Usage (/) ---
Filesystem        Size    Used   Avail Capacity iused ifree %iused  Mounted on
/dev/disk3s1s1   228Gi    16Gi   4.2Gi    80%    459k   44M    1%   /

--- Memory Usage ---
Total: 8.00 GiB | Used: 6.29 GiB | Free: 1.71 GiB

--- Top 5 Processes by Memory ---
  PID USER             %MEM  %CPU COMM
80597 rahulgupta        2.7   0.1 Google Chrome
65601 rahulgupta        1.9   4.0 com.apple.Virtualization.VirtualMachine
65107 rahulgupta        1.6   0.3 Google Chrome Helper (Aperitif Renderer)
64866 rahulgupta        1.5   9.5 Code Helper (Renderer)
  644 _coreaudiod       1.3   0.0 coreaudiod
========================================
Saved report to: /Users/rahulgupta/Desktop/DevsecCops/assignment1-linux-git/sysinfo_2026-11-27.log
```

#### Bonus: Hourly Cron Job

To run `sysinfo.sh` automatically every hour and append to `sysinfo_YYYY-MM-DD.log`, add the following line with `crontab -e`:

```cron
0 * * * * /path/to/assignment1-linux-git/sysinfo.sh >/dev/null 2>&1
```

### 2. Log Report (`log_report.sh`)

```bash
./log_report.sh sample_access.log
```

#### Sample Output

```text
========================================
Log Report: sample_access.log
========================================
Total Requests : 12
404 Errors     : 4

Top 3 IP Addresses:
  5 requests - 192.168.1.10
  3 requests - 172.16.0.5
  3 requests - 10.0.0.25
========================================
```

Running without arguments displays a usage message and exits with status `1`:

```bash
./log_report.sh
```

```text
Error: No log file provided.
Usage: log_report.sh <log_file>
Example: log_report.sh sample_access.log
```
