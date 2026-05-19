#!/data/data/com.termux/files/usr/bin/bash
while true; do
    pgrep -f "isabel_v15.js" > /dev/null || (cd "$ROOT_DIR" && nohup node isabel_v15.js &)
    renice -n -20 -p $(pgrep -f "node isabel_v15.js") 2>/dev/null || true
    sleep 5
done
