#!/data/data/com.termux/files/usr/bin/bash
# VERIFICADOR INMORTAL - REVIVE EL SISTEMA SI MUERE

RUTA_BASE="${HOME}/ZEUS_LEVIATAN_Ω"
PID_FILE="${RUTA_BASE}/engine.pid"
LOG="${RUTA_BASE}/logs/resurreccion.log"

# Verificar si el motor está vivo
if [ -f "$PID_FILE" ]; then
    PID=$(cat "$PID_FILE")
    if ! kill -0 "$PID" 2>/dev/null; then
        echo "$(date): ¡MOTOR CAÍ! REINICIANDO..." >> "$LOG"
        cd "$RUTA_BASE"
        nohup "${RUTA_BASE}/core/zeus_poder_total.sh" >> "${RUTA_BASE}/logs/resurreccion.log" 2>&1 &
        NEW_PID=$!
        echo $NEW_PID > "$PID_FILE"
        echo "$(date): RESUCITADO con PID $NEW_PID" >> "$LOG"
    fi
else
    echo "$(date): PID FILE NO EXISTE. INICIANDO..." >> "$LOG"
    cd "$RUTA_BASE"
    nohup "${RUTA_BASE}/core/zeus_poder_total.sh" >> "${RUTA_BASE}/logs/resurreccion.log" 2>&1 &
    NEW_PID=$!
    echo $NEW_PID > "$PID_FILE"
fi
