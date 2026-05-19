#!/bin/bash
MEM_LIMIT=512000 # 512MB
while true; do
    PID=$(pgrep -f "python3 oracle_core.py")
    if [ -n "$PID" ]; then
        RSS=$(grep VmRSS /proc/$PID/status | awk '{print $2}')
        if [ "$RSS" -gt "$MEM_LIMIT" ]; then
            kill -9 $PID
            python3 oracle_core.py &
        fi
    fi
    sleep 30
done
