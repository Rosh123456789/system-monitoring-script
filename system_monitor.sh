#!/bin/bash

# ============================================================
# system_monitor.sh
# Description : Monitors disk, memory, and top processes
#               Alerts when usage crosses defined thresholds
# Author      : Roshni
# Date        : 2025-05-31
# ============================================================

# ----------- THRESHOLDS (edit these values if needed) -------
DISK_THRESHOLD=80       # Alert when disk usage is above 80%
MEMORY_THRESHOLD=80     # Alert when memory usage is above 80%
TOP_PROCESS_COUNT=5     # Number of top processes to display
LOG_FILE="monitor.log"  # Log file to save alerts
# ------------------------------------------------------------

# ---- Colors for output ----
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# ---- Function: Print a section header ----
print_header() {
    echo ""
    echo "========================================"
    echo "  $1"
    echo "========================================"
}

# ---- Function: Log message to file ----
log_message() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG_FILE"
}

# ============================================================
# FUNCTION 1 - Check Disk Usage
# ============================================================
check_disk() {
    print_header "DISK USAGE"

    # df -H shows disk usage in human readable format
    # We skip the header line and loop through each filesystem
    df -H | grep -vE "^Filesystem|tmpfs" | while read -r line; do

        # Extract usage percentage (column 5) and mount point (column 6)
        usage=$(echo "$line" | awk '{print $5}' | tr -d '%')
        mount=$(echo "$line" | awk '{print $6}')

        # Skip if usage is not a number
        if ! echo "$usage" | grep -qE '^[0-9]+$'; then
            continue
        fi

        # Compare usage against threshold and display result
        if [ "$usage" -ge "$DISK_THRESHOLD" ]; then
            echo -e "${RED}[ALERT] Disk $mount is ${usage}% full - Action needed!${NC}"
            log_message "ALERT: Disk $mount is ${usage}% full (threshold: ${DISK_THRESHOLD}%)"

        elif [ "$usage" -ge $(( DISK_THRESHOLD - 10 )) ]; then
            echo -e "${YELLOW}[WARN]  Disk $mount is ${usage}% full - Monitor closely${NC}"
            log_message "WARN: Disk $mount is ${usage}% full"

        else
            echo -e "${GREEN}[OK]    Disk $mount is ${usage}% full${NC}"
        fi
    done
}

# ============================================================
# FUNCTION 2 - Check Memory Usage
# ============================================================
check_memory() {
    print_header "MEMORY USAGE"

    # free -m shows memory in megabytes
    total=$(free -m | awk '/^Mem:/ {print $2}')
    used=$(free -m  | awk '/^Mem:/ {print $3}')
    free=$(free -m  | awk '/^Mem:/ {print $4}')

    # Calculate usage percentage
    percent=$(( used * 100 / total ))

    # Display memory details
    echo "  Total   : ${total} MB"
    echo "  Used    : ${used} MB"
    echo "  Free    : ${free} MB"
    echo "  Usage   : ${percent}%"
    echo ""

    # Alert based on threshold
    if [ "$percent" -ge "$MEMORY_THRESHOLD" ]; then
        echo -e "${RED}[ALERT] Memory usage is ${percent}% - High memory usage!${NC}"
        log_message "ALERT: Memory usage is ${percent}% (threshold: ${MEMORY_THRESHOLD}%)"

    elif [ "$percent" -ge $(( MEMORY_THRESHOLD - 10 )) ]; then
        echo -e "${YELLOW}[WARN]  Memory usage is ${percent}% - Watch for increase${NC}"
        log_message "WARN: Memory usage is ${percent}%"

    else
        echo -e "${GREEN}[OK]    Memory usage is ${percent}% - Normal${NC}"
        log_message "OK: Memory usage is ${percent}%"
    fi
}

# ============================================================
# FUNCTION 3 - Display Top Processes
# ============================================================
check_processes() {
    print_header "TOP $TOP_PROCESS_COUNT PROCESSES BY CPU USAGE"

    # ps aux lists all running processes
    # sort -rk3 sorts by CPU column (column 3) in reverse (highest first)
    # head -n shows only top N results
    echo "  PID     USER       %CPU  %MEM  COMMAND"
    echo "  ----------------------------------------"
    ps aux --no-headers | sort -rk 3 | head -n "$TOP_PROCESS_COUNT" | \
        awk '{printf "  %-7s %-10s %-5s %-5s %s\n", $2, $1, $3, $4, $11}'

    print_header "TOP $TOP_PROCESS_COUNT PROCESSES BY MEMORY USAGE"
    echo "  PID     USER       %CPU  %MEM  COMMAND"
    echo "  ----------------------------------------"
    ps aux --no-headers | sort -rk 4 | head -n "$TOP_PROCESS_COUNT" | \
        awk '{printf "  %-7s %-10s %-5s %-5s %s\n", $2, $1, $3, $4, $11}'
}

# ============================================================
# MAIN - Runs all checks
# ============================================================
echo ""
echo "========================================"
echo "  SYSTEM MONITOR REPORT"
echo "  Date     : $(date '+%Y-%m-%d %H:%M:%S')"
echo "  Hostname : $(hostname)"
echo "  Uptime   : $(uptime -p)"
echo "========================================"

log_message "===== Report Started ====="

check_disk
check_memory
check_processes

echo ""
echo "========================================"
echo "  Report complete. Log: $LOG_FILE"
echo "========================================"
echo ""

log_message "===== Report Finished ====="
