#!/usr/bin/env bash

echo "=== SYSTEM TRIAGE REPORT ==="
echo "Hostname : $(hostname)"
echo "Date     : $(date '+%Y-%m-%d %H:%M:%S')"
echo "Uptime   : $(uptime -p 2>/dev/null || uptime)"
echo ""

echo "--- CPU & Load ---"
uptime
echo ""

echo "--- Memory (MB) ---"
free -m
echo ""

echo "--- Disk Usage ---"
df -h --exclude-tmpfs --exclude-overlay 2>/dev/null || df -h
echo ""

echo "--- Failed Systemd Units ---"
systemctl --failed --no-pager || true
echo ""

echo "--- Recent Kernel/System Errors (last 10) ---"
journalctl -p 3 -xb --no-pager -n 10 2>/dev/null || tail -n 10 /var/log/syslog 2>/dev/null || echo "No system log source available."