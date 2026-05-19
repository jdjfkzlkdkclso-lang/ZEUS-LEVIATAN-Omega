#!/bin/bash
echo "⚡ LEVIATÁN MINIMAL - MODO DEPREDADOR⁹⁰ ⚡"
DOMINIO=${1:-ejemplo.com}
LOG_DIR="./logs_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$LOG_DIR"

echo "🔍 ESCANEANDO: $DOMINIO" | tee "$LOG_DIR/reporte.txt"

# DNS BASICO
echo -e "\n📡 REGISTROS DNS:" | tee -a "$LOG_DIR/reporte.txt"
dig +short A "$DOMINIO" 2>/dev/null | sed 's/^/  ▪ A: /' | tee -a "$LOG_DIR/reporte.txt"
dig +short MX "$DOMINIO" 2>/dev/null | sort -n | sed 's/^/  ▪ MX: /' | tee -a "$LOG_DIR/reporte.txt"
dig +short NS "$DOMINIO" 2>/dev/null | sed 's/^/  ▪ NS: /' | tee -a "$LOG_DIR/reporte.txt"

# SUBDOMINIOS COMUNES
echo -e "\n🌐 SUBDOMINIOS ACTIVOS:" | tee -a "$LOG_DIR/reporte.txt"
for sub in www mail ftp blog api dev test admin portal cpanel webmail; do
    if host "${sub}.${DOMINIO}" &>/dev/null; then
        echo "  ▪ ${sub}.${DOMINIO}" | tee -a "$LOG_DIR/reporte.txt"
    fi
done

# BUCKETS S3 (MONETIZABLES)
echo -e "\n☁️ BUCKETS S3 (POTENCIALMENTE MONETIZABLES):" | tee -a "$LOG_DIR/reporte.txt"
for b in "$DOMINIO" "${DOMINIO//./-}" "assets.$DOMINIO" "media.$DOMINIO" "static.$DOMINIO" "uploads.$DOMINIO"; do
    if curl -sI "https://${b}.s3.amazonaws.com" 2>/dev/null | grep -q "200\|403"; then
        echo "  🟢 ${b}.s3.amazonaws.com [RESPONDE]" | tee -a "$LOG_DIR/reporte.txt"
        echo "     ⚠️ POTENCIALMENTE PÚBLICO" | tee -a "$LOG_DIR/reporte.txt"
    fi
done

# EXTRACCIÓN DE EMAILS
echo -e "\n📧 EMAILS ENCONTRADOS:" | tee -a "$LOG_DIR/reporte.txt"
curl -sL "https://$DOMINIO" 2>/dev/null | grep -Eo '[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}' | sort -u | while read -r email; do
    echo "  ▪ $email" | tee -a "$LOG_DIR/reporte.txt"
done

echo -e "\n✅ REPORTE COMPLETO: $LOG_DIR/reporte.txt"
