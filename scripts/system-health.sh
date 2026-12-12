#!/usr/bin/env bash

CPU_THRESHOLD=80
MEMORY_THRESHOLD=80
DISK_THRESHOLD=80
LOG_FILE="$HOME/system-health.log"

CPU=$(top -bn2 -d 1 | awk '/Cpu\(s\)/ {usage=100-$8} END {printf "%.0f", usage}')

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
        echo "$(date) - ALERT: $1 usage is $2%" | tee -a "$LOG_FILE"
    else
        echo "$1 usage is normal."
    fi
}

check_usage "CPU" "$CPU" "$CPU_THRESHOLD"
check_usage "Memory" "$MEMORY" "$MEMORY_THRESHOLD"
check_usage "Disk" "$DISK" "$DISK_THRESHOLD"

echo "================================"
