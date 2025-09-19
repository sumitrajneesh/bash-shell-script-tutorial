#!/bin/bash

# Define log file for daily health check
LOG_FILE="/var/log/health_check.log"

# Get current date and time
DATE=$(date "+%Y-%m-%d %H:%M:%S")

# CPU Usage
CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print $2 + $4}')

# Memory Usage
MEM_TOTAL=$(free -m | awk '/Mem:/ {print $2}')
MEM_USED=$(free -m | awk '/Mem:/ {print $3}')
MEM_FREE=$(free -m | awk '/Mem:/ {print $4}')

# Disk Space Usage
DISK_USAGE=$(df -h / | awk 'NR==2 {print $5}')

# Top 5 Processes by Memory Usage
TOP_PROCESSES=$(ps aux --sort=-%mem | awk 'NR<=5 {print $0}')

# System Uptime
UPTIME=$(uptime -p)

# Network Usage (Optional)
NET_USAGE=$(ifconfig eth0 | grep 'RX packets' | awk '{print $5}')

# Log System Health
echo "---------- Health Check Report: $DATE ----------" >> $LOG_FILE
echo "CPU Usage: $CPU_USAGE%" >> $LOG_FILE
echo "Memory Usage: Total=${MEM_TOTAL}MB, Used=${MEM_USED}MB, Free=${MEM_FREE}MB" >> $LOG_FILE
echo "Disk Usage: $DISK_USAGE" >> $LOG_FILE
echo "Top 5 Memory-Consuming Processes:" >> $LOG_FILE
echo "$TOP_PROCESSES" >> $LOG_FILE
echo "System Uptime: $UPTIME" >> $LOG_FILE
echo "Network Usage: $NET_USAGE bytes" >> $LOG_FILE
echo "-------------------------------------------------" >> $LOG_FILE