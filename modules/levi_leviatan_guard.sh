#!/data/data/com.termux/files/usr/bin/bash
while true; do
    if ! pgrep -f "isabel_unificada.js" > /dev/null; then
        echo "⚠️ [LEVIATÁN] Caída detectada. Reiniciando Monopolio..."
        nohup node isabel_unificada.js >> $HOME/storage/shared/Documents/ttf/isabel.log 2>&1 &
    fi
    # Prioridad de Élite
    renice -n -20 -p $(pgrep -f "node isabel_unificada.js") 2>/dev/null
    sleep 10
done
