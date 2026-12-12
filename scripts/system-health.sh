#!/usr/bin/env bash

CPU_THRESHOLD=80
MEMORY_THRESHOLD=80
DISK_THRESHOLD=80
PROCESS_THRESHOLD=300

LOG_FILE="$HOME/system-health.log"

CPU=$(LC_ALL=C top -bn2 -d 1 | awk '/Cpu\(s\)/ {usage=100-$8} END {printf "%.0f", usage}')
MEMORY=$(free | awk '/Mem:/ {printf "%.0f", ($2-$7)/$2*100}')
DISK=$(df -P / | awk 'NR==2 {gsub(/%/,"",$5); print $5}')
PROCESSES=$(ps -e --no-headers | wc -l)

echo "===== System Health Report ====="
echo "Date: $(date)"
echo "CPU Usage: $CPU%"
echo "Memory Usage: $MEMORY%"
echo "Disk Usage: $DISK%"
echo "Running Processes: $PROCESSES"

check_usage() {
    if [ "$2" -ge "$3" ]; then
        echo "$(date) - ALERT: $1 is $2$4 (Threshold: $3$4)" | tee -a "$LOG_FILE"
    else
        echo "$1 is normal."
    fi
}

check_usage "CPU usage" "$CPU" "$CPU_THRESHOLD" "%"
check_usage "Memory usage" "$MEMORY" "$MEMORY_THRESHOLD" "%"
check_usage "Disk usage" "$DISK" "$DISK_THRESHOLD" "%"
check_usage "Process count" "$PROCESSES" "$PROCESS_THRESHOLD" ""

echo "================================"
