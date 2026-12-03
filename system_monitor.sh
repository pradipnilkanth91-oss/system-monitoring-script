
#!/bin/bash

# ==========================================
# System Monitoring and Alerting Script
# DevOps Institute Mumbai Capstone
# ==========================================

LOG_FILE="system_monitor.log"

DISK_THRESHOLD=80
MEMORY_THRESHOLD=80
CPU_THRESHOLD=80

# Logging function
log_message() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

echo "======================================"
echo "       SYSTEM MONITORING REPORT"
echo "======================================"

# 1. Disk Monitoring
echo ""
echo "Checking Disk Usage..."

DISK_USAGE=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')

echo "Disk Usage: ${DISK_USAGE}%"

if [ "$DISK_USAGE" -ge "$DISK_THRESHOLD" ]; then
    log_message "WARNING: Disk usage is HIGH!"
else
    echo "Disk Status: NORMAL"
fi

# 2. Memory Monitoring
echo ""
echo "Checking Memory Usage..."

MEMORY_USAGE=$(free | awk '/Mem:/ {printf "%.0f", $3/$2*100}')

echo "Memory Usage: ${MEMORY_USAGE}%"

if [ "$MEMORY_USAGE" -ge "$MEMORY_THRESHOLD" ]; then
    log_message "WARNING: Memory usage is HIGH!"
else
    echo "Memory Status: NORMAL"
fi

# 3. CPU Monitoring
echo ""
echo "Checking CPU Usage..."

CPU_IDLE=$(top -bn1 | awk -F'[, ]+' '/Cpu\(s\)/ {for(i=1;i<=NF;i++) if($i=="id") {print $(i-1); exit}}')

if [ -z "$CPU_IDLE" ]; then
    CPU_IDLE=$(top -bn1 | awk -F'[, ]+' '/%Cpu/ {for(i=1;i<=NF;i++) if($i=="id") {print $(i-1); exit}}')
fi

CPU_USAGE=$(awk -v idle="$CPU_IDLE" 'BEGIN {printf "%.0f", 100-idle}')

echo "CPU Usage: ${CPU_USAGE}%"

if [ "$CPU_USAGE" -ge "$CPU_THRESHOLD" ]; then
    log_message "WARNING: CPU usage is HIGH!"
else
    echo "CPU Status: NORMAL"
fi

# 4. Top 5 CPU Consuming Processes
echo ""
echo "Top 5 CPU Consuming Processes"

ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6

echo ""
echo "Monitoring Completed!"
echo "======================================"

