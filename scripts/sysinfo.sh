#!/usr/bin/env bash
set -euo pipefail

echo "===== System Information ====="

echo "Current User: $(whoami)"
echo "Effective UID: $(id -u)"
echo "Hostname: $(hostname)"
echo "Kernel Release: $(uname -r)"
echo "System Date: $(date -Iseconds)"

echo
echo "===== Disk Usage ====="
df -h

echo
echo "===== Memory Usage ====="
free -h

echo
echo "===== Docker Status ====="

if command -v docker >/dev/null 2>&1; then
    if docker info >/dev/null 2>&1; then
        echo "Docker daemon is running."
    else
        echo "Docker daemon is not running or is inaccessible."
    fi
else
    echo "Docker is not installed."
fi
