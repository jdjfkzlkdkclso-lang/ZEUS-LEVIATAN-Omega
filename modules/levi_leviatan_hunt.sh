#!/bin/bash
if [[ ! "$BASH_VERSION" ]]; then
    echo -e "\033[0;31m[✗] Este script debe ejecutarse con bash, no con sh\033[0m"
    echo "Uso: bash $0 <dominio>"
    exit 1
fi

set -euo pipefail
shopt -s nocasematch nullglob

VERSION="LEVIATAN_HUNT_v9.3_ELITE⁹⁰_FINAL"
FECHA_OPERACION=$(date +"%Y-%m-%d_%H-%M-%S")
LOG_DIR="./hunt_logs_${FECHA_OPERACION}"
mkdir -p "$LOG_DIR"

declare -A ACTIVOS_CAZADOS
declare -A ACTIVOS_VALIDADOS
declare -A ACTIVOS_MONETIZABLES
declare -A ACTIVOS_IPS
declare -A ACTIVOS_SUBDOMINIOS

TOTAL_ACTIVOS=0
PUNTAJE_CAZA=0
NIVEL_DEPREDACION="MAXIMO"
ERROR_COUNT=0

ROJO='\033[0;31m'
VERDE='\033[0;32m'
AMARILLO='\033[1;33m'
AZUL='\033[0;34m'
MAGENTA='\033[0;35m'
CIAN='\033[0;36m'
BLANCO='\033[1;37m'
NC='\033[0m'

MASTER_LOG="${LOG_DIR}/hades_master.log"
exec 2>>"$MASTER_LOG"

log() {
    local level="$1" message="$2" timestamp=$(date +"%H:%M:%S")
    case "$level" in
        "INFO")  echo -e "${VERDE}[${timestamp}]${NC} ${message}" ;;
        "WARN")  echo -e "${AMARILLO}[${timestamp}]${NC} ${message}" ;;
        "ERROR") echo -e "${ROJO}[${timestamp}]${NC} ${message}" ;;
        "HIT")   echo -e "${MAGENTA}[${timestamp}]${NC} ${message}" ;;
        "DATA")  echo -e "${CIAN}[${timestamp}]${NC} ${message}" ;;
        *)       echo -e "${BLANCO}[${timestamp}]${NC} ${message}" ;;
    esac
    echo "[$timestamp][$level] $message" >> "$MASTER_LOG"
}

mostrar_banner() {
    clear
    cat << 'BANNER' > "${LOG_DIR}/banner.tmp"
╔══════════════════════════════════════════════════════════════════╗
║                      ▀▄   ▄▀                                     ║
║                      ▄█▀███▄█▀██████████████████████████▀█▄███▀█▄║
║   ██╗  ██╗ █████╗ ██████╗ ███████╗███████╗    ██████╗ ██████╗   ║
║   ██║  ██║██╔══██╗██╔══██╗██╔════╝██╔════╝    ██╔══██╗██╔══██╗  ║
║   ███████║███████║██║  ██║█████╗  ███████╗    ██████╔╝██║  ██║  ║
║   ██╔══██║██╔══██║██║  ██║██╔══╝  ╚════██║    ██╔══██╗██║  ██║  ║
║   ██║  ██║██║  ██║██████╔╝███████╗███████║    ██║  ██║██████╔╝  ║
║   ╚═╝  ╚═╝╚═╝  ╚═╝╚═════╝ ╚══════╝╚══════╝    ╚═╝  ╚═╝╚═════╝   ║
║                    ▀▄   ▄▀    LEVIATÁN EN MODO CAZA              ║
╚══════════════════════════════════════════════════════════════════╝
BANNER
    cat "${LOG_DIR}/banner.tmp"
    rm "${LOG_DIR}/banner.tmp"
    log "INFO" "Fecha: ${AMARILLO}${FECHA_OPERACION}${NC}"
    log "INFO" "Nivel: ${AMARILLO}${NIVEL_DEPREDACION}⁹⁰${NC}"
    log "INFO" "Modo: ${CIAN}CAZA DE ACTIVOS${NC}"
    log "INFO" "Logs: ${AMARILLO}${LOG_DIR}${NC}"
    echo ""
    sleep 1
}

verificar_arsenal() {
    log "INFO" "Verificando arsenal..."
    DEPENDENCIAS=("curl" "grep" "awk" "sed" "dig" "whois" "openssl" "host")
    FALTANTES=()
    for cmd in "${DEPENDENCIAS[@]}"; do
        if ! command -v "$cmd" &> /dev/null; then
            log "WARN" "✗ $cmd no disponible"
            FALTANTES+=("$cmd")
        else
            log "INFO" "✓ $cmd listo"
        fi
    done
    if [ ${#FALTANTES[@]} -gt 0 ]; then
        log "WARN" "Instalando: ${FALTANTES[*]}"
        if command -v pkg &> /dev/null; then
            pkg update -y && pkg install -y "${FALTANTES[@]}" 2>/dev/null || true
        fi
    fi
    log "INFO" "Arsenal listo"
    echo ""
}

sanitizar_dominio() {
    echo "$1" | sed -E 's#https?://##g' | sed -E 's#/.*##g' | sed -E 's#[^a-zA-Z0-9.-]##g'
}

escanear_superficie() {
    local dominio="$1" log_file="${LOG_DIR}/superficie_${dominio}.log"
    log "HIT" "Escaneando $dominio"
    {
        echo "★ SUPERFICIE - $(date)"
        echo "★ DOMINIO: $dominio"
        echo ""
        echo "【 DNS 】"
        dig +short A "$dominio" 2>/dev/null | sed 's/^/  ▪ A: /'
        dig +short MX "$dominio" 2>/dev/null | sort -n | sed 's/^/  ▪ MX: /'
        dig +short NS "$dominio" 2>/dev/null | sed 's/^/  ▪ NS: /'
        echo ""
        echo "【 SUBDOMINIOS 】"
        for sub in www mail ftp blog api dev test admin portal cpanel webmail; do
            if host "${sub}.${dominio}" &>/dev/null; then
                echo "  ▪ ${sub}.${dominio} [ACTIVO]"
                PUNTAJE_CAZA=$((PUNTAJE_CAZA + 1))
            fi
        done
    } >> "$log_file"
    TOTAL_ACTIVOS=$((TOTAL_ACTIVOS + $(grep -c "▪" "$log_file" 2>/dev/null || echo 0)))
}

cazar_activos_nube() {
    local dominio="$1" log_file="${LOG_DIR}/nube_${dominio}.log"
    log "HIT" "Cazando en nube: $dominio"
    {
        echo "★ NUBE - $(date)"
        echo "★ DOMINIO: $dominio"
        echo ""
        echo "【 BUCKETS S3 】"
        for b in "$dominio" "${dominio//./-}" "assets.$dominio" "media.$dominio" "static.$dominio"; do
            if curl -sI "https://${b}.s3.amazonaws.com" 2>/dev/null | grep -q "200\|403"; then
                echo "  ▪ ${b}.s3.amazonaws.com [RESPONDE]"
                ACTIVOS_MONETIZABLES["s3_${b}"]="CRITICO"
                PUNTAJE_CAZA=$((PUNTAJE_CAZA + 5))
            fi
        done
        echo ""
        echo "【 AZURE BLOBS 】"
        for b in "$dominio" "${dominio//./-}" "assets" "media"; do
            if curl -sI "https://${b}.blob.core.windows.net" 2>/dev/null | grep -q "200\|403"; then
                echo "  ▪ ${b}.blob.core.windows.net [RESPONDE]"
                ACTIVOS_MONETIZABLES["azure_${b}"]="CRITICO"
                PUNTAJE_CAZA=$((PUNTAJE_CAZA + 5))
            fi
        done
    } >> "$log_file"
}

materializar_activos() {
    local dominio="$1" log_file="${LOG_DIR}/materializacion_${dominio}.log"
    log "HIT" "Materializando $dominio"
    {
        echo "★ MATERIALIZACIÓN - $(date)"
        echo "★ DOMINIO: $dominio"
        echo ""
        echo "【 EMAILS 】"
        content=$(timeout 5 curl -sL "https://$dominio" 2>/dev/null || timeout 5 curl -sL "http://$dominio" 2>/dev/null || echo "")
        if [ -n "$content" ]; then
            echo "$content" | grep -Eo '[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}' | sort -u | while read -r email; do
                echo "  ▪ $email"
                ACTIVOS_MONETIZABLES["email_$email"]="contacto"
                PUNTAJE_CAZA=$((PUNTAJE_CAZA + 2))
            done
        fi
    } >> "$log_file"
}

resumen_final() {
    local dominio="$1" resumen="${LOG_DIR}/resumen_${dominio}.txt"
    {
        echo "★══════════════════════════════════════════════════★"
        echo "★ RESUMEN FINAL - LEVIATÁN HUNT v9.3"
        echo "★ DOMINIO: $dominio"
        echo "★ FECHA: $(date)"
        echo "★══════════════════════════════════════════════════★"
        echo ""
        echo "TOTAL ACTIVOS: $TOTAL_ACTIVOS"
        echo "PUNTAJE CAZA: $PUNTAJE_CAZA"
        echo ""
        echo "ACTIVOS MONETIZABLES:"
        for k in "${!ACTIVOS_MONETIZABLES[@]}"; do
            echo "  ▪ $k : ${ACTIVOS_MONETIZABLES[$k]}"
        done
        echo ""
        echo "LOGS: $LOG_DIR"
    } > "$resumen"
    cat "$resumen"
    log "HIT" "Resumen guardado"
}

main() {
    if [ $# -lt 1 ]; then
        echo "Uso: bash $0 <dominio>"
        exit 1
    fi
    dominio=$(sanitizar_dominio "$1")
    mostrar_banner
    verificar_arsenal
    escanear_superficie "$dominio"
    cazar_activos_nube "$dominio"
    materializar_activos "$dominio"
    resumen_final "$dominio"
}

main "$@"
