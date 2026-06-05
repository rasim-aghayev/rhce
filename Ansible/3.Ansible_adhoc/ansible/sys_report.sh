#!/bin/bash

REPORT_FILE="$HOME/report.txt"

echo "==== System Report: $(date) ====" >> "$REPORT_FILE"
echo "Memory Usage:" >> "$REPORT_FILE"
free -h >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"
echo "Disk Usage:" >> "$REPORT_FILE"
df -h >> "$REPORT_FILE"
echo "===============================" >> "$REPORT_FILE"

