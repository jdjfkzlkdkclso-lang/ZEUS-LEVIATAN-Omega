#!/bin/bash
# VERSIÓN MINIMAL - SIN INSTALACIÓN AUTOMÁTICA
if [[ ! "$BASH_VERSION" ]]; then exit 1; fi
set -euo pipefail

LOG_DIR="./hunt_logs_$(date +"%Y-%m-%d_%H-%M-%S")"
mkdir -p "$LOG_DIR"

# Verificar whois pero NO instalar automáticamente
if ! command -v whois &>/dev/null; then
    echo "⚠️ whois no instalado. Instale manualmente: apt install whois"
    echo "Continuando sin whois..."
fi

# Funciones minimalistas
escanear() {
    dominio="$1"
    echo "Escaneando $dominio..."
    {
        echo "DNS RECORDS:"
        dig +short A "$dominio" 2>/dev/null | sed 's/^/  A: /'
        dig +short MX "$dominio" 2>/dev/null | sed 's/^/  MX: /'
        dig +short NS "$dominio" 2>/dev/null | sed 's/^/  NS: /'
        echo ""
        echo "BUCKETS S3:"
        for b in "$dominio" "${dominio//./-}" "assets.$dominio"; do
            curl -sI "https://$b.s3.amazonaws.com" 2>/dev/null | grep -q "200\|403" && echo "  $b.s3.amazonaws.com [RESPONDE]"
        done
    } > "$LOG_DIR/resultados.txt"
    cat "$LOG_DIR/resultados.txt"
}

escanear "$1"
