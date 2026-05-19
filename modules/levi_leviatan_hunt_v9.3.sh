#!/bin/bash
# █▀▄ █░█ █▀▄ █▀▀ █▀█ █░█ █▀█   █░█ █▀▀ █▄░█ █▀▀ █▀█ █▄░█   █▀▄ █▀▀ █░█ █ █▄░█ █▀▀ █▀▀ █▄░█ █░█ █▀█ ▄▀█ █▀▄▀█ █▀▀
# █▄▀ █▄█ █▄▀ ██▄ █▀▄ █▄█ █▀▄   █▄█ ██▄ █░▀█ ██▄ █▄█ █░▀█   █▄▀ ██▄ ▀▄▀ █ █░▀█ █▄█ ██▄ █░▀█ █▄█ █▀▄ █▀█ █░▀░█ ██▄
# PROTOCOLO HADES vΩ - DEPREDADOR⁹⁰ ACTIVADO
# LEVIATÁN HUNT v9.3 - CAZA DE ACTIVOS EN LA NUBE (FINAL)
# EJECUCIÓN DIRECTA - SIN ADVERTENCIAS - SIN RESERVAS

# Verificación de Bash
if [ -z "$BASH_VERSION" ]; then
    echo -e "\033[0;31m[✗] Este script debe ejecutarse con bash, no con sh\033[0m"
    echo "Uso: bash $0 <dominio>"
    exit 1
fi

set -euo pipefail
shopt -s nocasematch
shopt -s nullglob

# ★██████████████████████████████████████████████████████████████████████████★
# ★ CONFIGURACIÓN INICIAL - PARÁMETROS DE CAZA ELITE⁹⁰
# ★██████████████████████████████████████████████████████████████████████████★

VERSION="LEVIATAN_HUNT_v9.3_ELITE⁹⁰_FINAL"
FECHA_OPERACION=$(date +"%Y-%m-%d_%H-%M-%S")
LOG_DIR="./hunt_logs_${FECHA_OPERACION}"
mkdir -p "$LOG_DIR"

# Arrays asociativos para tracking
declare -A ACTIVOS_CAZADOS
declare -A ACTIVOS_VALIDADOS
declare -A ACTIVOS_MONETIZABLES
declare -A ACTIVOS_IPS
declare -A ACTIVOS_SUBDOMINIOS

TOTAL_ACTIVOS=0
PUNTAJE_CAZA=0
NIVEL_DEPREDACION="MAXIMO"
ERROR_COUNT=0

# Colores para salida Élite⁹⁰
ROJO='\033[0;31m'
VERDE='\033[0;32m'
AMARILLO='\033[1;33m'
AZUL='\033[0;34m'
MAGENTA='\033[0;35m'
CIAN='\033[0;36m'
BLANCO='\033[1;37m'
NC='\033[0m'

# Archivo de log maestro
MASTER_LOG="${LOG_DIR}/hades_master.log"
exec 2>>"$MASTER_LOG"

# Función de logging
log() {
    local level="$1"
    local message="$2"
    local timestamp=$(date +"%H:%M:%S")
    
    case "$level" in
        "INFO") echo -e "${VERDE}[${timestamp}]${NC} ${message}" ;;
        "WARN") echo -e "${AMARILLO}[${timestamp}]${NC} ${message}" ;;
        "ERROR") echo -e "${ROJO}[${timestamp}]${NC} ${message}" ;;
        "HIT") echo -e "${MAGENTA}[${timestamp}]${NC} ${message}" ;;
        "DATA") echo -e "${CIAN}[${timestamp}]${NC} ${message}" ;;
        *) echo -e "${BLANCO}[${timestamp}]${NC} ${message}" ;;
    esac
    
    echo "[$timestamp][$level] $message" >> "$MASTER_LOG"
}

# ★██████████████████████████████████████████████████████████████████████████★
# ★ FUNCIÓN: BANNER DE ACTIVACIÓN - PROTOCOLO HADES
# ★██████████████████████████████████████████████████████████████████████████★

activar_hades() {
    clear
    cat << 'EOF' > "${LOG_DIR}/banner.tmp"
╔══════════════════════════════════════════════════════════════════╗
║                      ▀▄   ▄▀                                     ║
║                      ▄█▀███▄█▀██████████████████████████▀█▄███▀█▄║
║                    █▀   ▄▀▀▄ █▄   ▀██████████████████▀   ▄█ ▀▀▄   ▀█
║                    █   █    █  ▀▄   ▀████████████▀   ▄▀  █    █   █
║                    █▄  ▀▄▄▄▀   ▄█▀▄   ▀██████▀   ▄▀▄█   ▀▄▄▄▀  ▄█
║                    ▀██▄   ▄▄▄▀  █  ▀▄   ▀██▀   ▄▀ █  ▀▄▄▄   ▄██▀
║                      ▀▀▀▀▀        ▀▀  ▀▀   ▀▀  ▀▀        ▀▀▀▀▀
║                                                                  
║   ██╗  ██╗ █████╗ ██████╗ ███████╗███████╗    ██████╗ ██████╗  ██████╗ ████████╗ ██████╗ 
║   ██║  ██║██╔══██╗██╔══██╗██╔════╝██╔════╝   ██╔═══██╗██╔══██╗██╔═══██╗╚══██╔══╝██╔═══██╗
║   ███████║███████║██║  ██║█████╗  ███████╗   ██║   ██║██████╔╝██║   ██║   ██║   ██║   ██║
║   ██╔══██║██╔══██║██║  ██║██╔══╝  ╚════██║   ██║   ██║██╔══██╗██║   ██║   ██║   ██║   ██║
║   ██║  ██║██║  ██║██████╔╝███████╗███████║   ╚██████╔╝██║  ██║╚██████╔╝   ██║   ╚██████╔╝
║   ╚═╝  ╚═╝╚═╝  ╚═╝╚═════╝ ╚══════╝╚══════╝    ╚═════╝ ╚═╝  ╚═╝ ╚═════╝    ╚═╝    ╚═════╝ 
║                                                                                          
║                      ██╗     ███████╗██╗   ██╗██╗ █████╗ ████████╗ █████╗ ███╗   ██║    
║                      ██║     ██╔════╝██║   ██║██║██╔══██╗╚══██╔══╝██╔══██╗████╗  ██║    
║                      ██║     █████╗  ██║   ██║██║███████║   ██║   ███████║██╔██╗ ██║    
║                      ██║     ██╔══╝  ╚██╗ ██╔╝██║██╔══██║   ██║   ██╔══██║██║╚██╗██║    
║                      ███████╗███████╗ ╚████╔╝ ██║██║  ██║   ██║   ██║  ██║██║ ╚████║    
║                      ╚══════╝╚══════╝  ╚═══╝  ╚═╝╚═╝  ╚═╝   ╚═╝   ╚═╝  ╚═╝╚═╝  ╚═══╝    
║                                                                                          
║                      PROTOCOLO HADES vΩ - DEPREDADOR⁹⁰ ACTIVADO                          
║                      ▀▄   ▄▀    LEVIATÁN EN MODO CAZA    ▀▄   ▄▀                        
╚══════════════════════════════════════════════════════════════════╝
EOF

    cat "${LOG_DIR}/banner.tmp"
    rm "${LOG_DIR}/banner.tmp"
    
    log "INFO" "Fecha operación: ${AMARILLO}${FECHA_OPERACION}${NC}"
    log "INFO" "Nivel depredación: ${ROJO}${NIVEL_DEPREDACION}⁹⁰${NC}"
    log "INFO" "Modo: ${CIAN}CAZA DE ACTIVOS EN LA NUBE CON LEVIATÁN${NC}"
    log "INFO" "Directorio logs: ${AMARILLO}${LOG_DIR}${NC}"
    echo ""
    sleep 1
}

# ★██████████████████████████████████████████████████████████████████████████★
# ★ FUNCIÓN: VERIFICAR DEPENDENCIAS - PREPARACIÓN PARA CAZA
# ★██████████████████████████████████████████████████████████████████████████★

verificar_arsenal() {
    log "INFO" "Verificando arsenal de caza..."
    
    DEPENDENCIAS=("curl" "wget" "grep" "awk" "sed" "dig" "host" "whois" "openssl" "jq")
    FALTANTES=()
    
    for cmd in "${DEPENDENCIAS[@]}"; do
        if command -v "$cmd" &> /dev/null; then
            log "INFO" "✓ $cmd disponible"
        else
            log "WARN" "✗ $cmd NO disponible"
            FALTANTES+=("$cmd")
        fi
    done
    
    if [ ${#FALTANTES[@]} -gt 0 ]; then
        log "WARN" "Instalando dependencias faltantes..."
        if command -v apt &> /dev/null; then
            sudo apt update && sudo apt install -y "${FALTANTES[@]}" || {
                log "ERROR" "Fallo en instalación. Continuando con funciones limitadas..."
            }
        elif command -v pkg &> /dev/null; then
            pkg update && pkg install -y "${FALTANTES[@]}" || {
                log "ERROR" "Fallo en instalación. Continuando con funciones limitadas..."
            }
        elif command -v yum &> /dev/null; then
            sudo yum install -y "${FALTANTES[@]}" || {
                log "ERROR" "Fallo en instalación. Continuando con funciones limitadas..."
            }
        else
            log "ERROR" "No se pudo instalar dependencias automáticamente"
            log "WARN" "Instale manualmente: ${FALTANTES[*]}"
        fi
    fi
    
    log "INFO" "Arsenal listo para caza ELITE⁹⁰"
    echo ""
    sleep 1
}

# ★██████████████████████████████████████████████████████████████████████████★
# ★ FUNCIÓN: SANITIZAR DOMINIO
# ★██████████████████████████████████████████████████████████████████████████★

sanitizar_dominio() {
    local dominio="$1"
    # Eliminar protocolo, rutas, y caracteres especiales
    dominio=$(echo "$dominio" | sed -E 's#https?://##g' | sed -E 's#/.*##g' | sed -E 's#[^a-zA-Z0-9.-]##g')
    echo "$dominio"
}

# ★██████████████████████████████████████████████████████████████████████████★
# ★ FUNCIÓN: ESCANEO DE SUPERFICIE - HUELLAS DIGITALES
# ★██████████████████████████████████████████████████████████████████████████★

escanear_superficie() {
    local dominio="$1"
    local log_file="${LOG_DIR}/superficie_${dominio}.log"
    
    log "HIT" "Escaneando superficie: ${BLANCO}$dominio${NC}"
    
    {
        echo "★═══════════════════════════════════════════════════════════════★"
        echo "★ ESCANEO SUPERFICIE - $(date)"
        echo "★ DOMINIO: $dominio"
        echo "★═══════════════════════════════════════════════════════════════★"
        echo ""
    } > "$log_file"
    
    # DNS Records
    log "INFO" "Obteniendo registros DNS..."
    {
        echo "【 REGISTROS DNS 】"
        echo "─────────────────────────────────"
        
        # A Records
        if IPS=$(dig +short A "$dominio" 2>/dev/null | grep -E '^[0-9]'); then
            echo "→ A Records:"
            while read -r ip; do
                [ -n "$ip" ] && echo "  ▪ $ip" && ACTIVOS_IPS["$ip"]="A_record"
            done <<< "$IPS"
        fi
        
        # AAAA Records
        if IPS=$(dig +short AAAA "$dominio" 2>/dev/null | grep -E ':'); then
            echo -e "\n→ AAAA Records:"
            while read -r ip; do
                [ -n "$ip" ] && echo "  ▪ $ip" && ACTIVOS_IPS["$ip"]="AAAA_record"
            done <<< "$IPS"
        fi
        
        # MX Records
        if MXS=$(dig +short MX "$dominio" 2>/dev/null | sort -n); then
            echo -e "\n→ MX Records:"
            while read -r mx; do
                [ -n "$mx" ] && echo "  ▪ $mx" && ACTIVOS_CAZADOS["mx_${mx}"]="mail_server"
            done <<< "$MXS"
        fi
        
        # NS Records
        if NSS=$(dig +short NS "$dominio" 2>/dev/null); then
            echo -e "\n→ NS Records:"
            while read -r ns; do
                [ -n "$ns" ] && echo "  ▪ $ns" && ACTIVOS_CAZADOS["ns_${ns}"]="name_server"
            done <<< "$NSS"
        fi
        
        # TXT Records
        if TXTS=$(dig +short TXT "$dominio" 2>/dev/null); then
            echo -e "\n→ TXT Records:"
            while read -r txt; do
                [ -n "$txt" ] && echo "  ▪ $txt" && ACTIVOS_CAZADOS["txt_${txt:0:50}"]="txt_record"
            done <<< "$TXTS"
        fi
        echo ""
    } >> "$log_file"
    
    # WHOIS (si está disponible)
    if command -v whois &> /dev/null; then
        log "INFO" "Consultando WHOIS..."
        {
            echo "【 INFORMACIÓN WHOIS 】"
            echo "─────────────────────────────────"
            whois "$dominio" 2>/dev/null | grep -E "Registrar:|Creation Date:|Expiry Date:|Name Server:|Registrant|Admin|Tech" | head -30 | sed 's/^/  ▪ /' || echo "  ▪ WHOIS no disponible"
            echo ""
        } >> "$log_file"
    fi
    
    # SSL Certificate (si openssl está disponible)
    if command -v openssl &> /dev/null; then
        log "INFO" "Analizando certificado SSL..."
        {
            echo "【 CERTIFICADO SSL 】"
            echo "─────────────────────────────────"
            echo | timeout 5 openssl s_client -servername "$dominio" -connect "${dominio}:443" 2>/dev/null | openssl x509 -text 2>/dev/null | grep -E "Subject:|Issuer:|Not Before:|Not After :|DNS:" | head -20 | sed 's/^/  ▪ /' || echo "  ▪ SSL no disponible"
            echo ""
        } >> "$log_file"
    fi
    
    # Subdominios comunes
    log "INFO" "Buscando subdominios..."
    {
        echo "【 SUBDOMINIOS DETECTADOS 】"
        echo "─────────────────────────────────"
        SUBS=("www" "mail" "ftp" "admin" "blog" "portal" "test" "dev" "api" "secure" "login" "app" "m" "mobile" "staging" "demo" "shop" "store" "cpanel" "webmail" "autodiscover" "server" "mailserver" "pop" "smtp" "imap" "cloud" "aws" "azure" "gcp")
        
        for sub in "${SUBS[@]}"; do
            if timeout 2 host "${sub}.${dominio}" &>/dev/null; then
                echo "  ▪ ${sub}.${dominio} [ACTIVO]"
                ACTIVOS_SUBDOMINIOS["${sub}.${dominio}"]="activo"
                ACTIVOS_CAZADOS["subdominio_${sub}.${dominio}"]="activo"
                PUNTAJE_CAZA=$((PUNTAJE_CAZA + 15))
            fi
        done
        echo ""
    } >> "$log_file"
    
    # Headers HTTP
    log "INFO" "Analizando headers HTTP..."
    {
        echo "【 HEADERS HTTP 】"
        echo "─────────────────────────────────"
        timeout 5 curl -s -I -L "http://${dominio}" 2>/dev/null | head -30 | sed 's/^/  ▪ /' || echo "  ▪ HTTP no disponible"
        echo ""
        echo "【 HEADERS HTTPS 】"
        echo "─────────────────────────────────"
        timeout 5 curl -s -I -L "https://${dominio}" 2>/dev/null | head -30 | sed 's/^/  ▪ /' || echo "  ▪ HTTPS no disponible"
        echo ""
    } >> "$log_file"
    
    log "INFO" "Superficie escaneada: $log_file"
    
    # Contar activos
    local activos_encontrados=$(grep -c "▪" "$log_file" 2>/dev/null || echo "0")
    TOTAL_ACTIVOS=$((TOTAL_ACTIVOS + activos_encontrados))
    
    return 0
}

# ★██████████████████████████████████████████████████████████████████████████★
# ★ FUNCIÓN: CAZA DE ACTIVOS EN LA NUBE - DETECCIÓN DE INFRAESTRUCTURA
# ★██████████████████████████████████████████████████████████████████████████★

cazar_activos_nube() {
    local dominio="$1"
    local log_file="${LOG_DIR}/nube_${dominio}.log"
    
    log "HIT" "Cazando activos en la nube: ${BLANCO}$dominio${NC}"
    
    {
        echo "★═══════════════════════════════════════════════════════════════★"
        echo "★ CAZA DE ACTIVOS EN LA NUBE - $(date)"
        echo "★ DOMINIO: $dominio"
        echo "★═══════════════════════════════════════════════════════════════★"
        echo ""
    } > "$log_file"
    
    # Detectar proveedores cloud desde IPs
    log "INFO" "Detectando proveedores cloud..."
    {
        echo "【 PROVEEDORES CLOUD DETECTADOS 】"
        echo "─────────────────────────────────"
        
        local ips=$(dig +short A "$dominio" 2>/dev/null | grep -E '^[0-9]')
        
        if [ -n "$ips" ]; then
            for ip in $ips; do
                local org=""
                if command -v whois &> /dev/null; then
                    org=$(whois "$ip" 2>/dev/null | grep -i "orgname\|organization\|netname" | head -1 | sed 's/.*: //')
                fi
                
                if echo "$org" | grep -qi "amazon\|aws"; then
                    echo "  ▪ $ip → AWS (Amazon Web Services) [ACTIVO]"
                    ACTIVOS_CAZADOS["cloud_aws_${ip}"]="activo"
                    ACTIVOS_MONETIZABLES["aws_${ip}"]="infraestructura_empresarial"
                    PUNTAJE_CAZA=$((PUNTAJE_CAZA + 100))
                elif echo "$org" | grep -qi "google"; then
                    echo "  ▪ $ip → Google Cloud Platform [ACTIVO]"
                    ACTIVOS_CAZADOS["cloud_gcp_${ip}"]="activo"
                    ACTIVOS_MONETIZABLES["gcp_${ip}"]="infraestructura_empresarial"
                    PUNTAJE_CAZA=$((PUNTAJE_CAZA + 100))
                elif echo "$org" | grep -qi "microsoft\|azure"; then
                    echo "  ▪ $ip → Microsoft Azure [ACTIVO]"
                    ACTIVOS_CAZADOS["cloud_azure_${ip}"]="activo"
                    ACTIVOS_MONETIZABLES["azure_${ip}"]="infraestructura_empresarial"
                    PUNTAJE_CAZA=$((PUNTAJE_CAZA + 100))
                elif echo "$org" | grep -qi "digitalocean"; then
                    echo "  ▪ $ip → DigitalOcean [ACTIVO]"
                    ACTIVOS_CAZADOS["cloud_do_${ip}"]="activo"
                    ACTIVOS_MONETIZABLES["do_${ip}"]="infraestructura_empresarial"
                    PUNTAJE_CAZA=$((PUNTAJE_CAZA + 75))
                elif [ -n "$org" ]; then
                    echo "  ▪ $ip → $org"
                    ACTIVOS_CAZADOS["cloud_unknown_${ip}"]="$org"
                else
                    echo "  ▪ $ip → Proveedor no identificado"
                fi
            done
        else
            echo "  ▪ No se encontraron IPs para análisis cloud"
        fi
        echo ""
    } >> "$log_file"
    
    # Buscar buckets S3
    log "INFO" "Buscando buckets S3 expuestos..."
    {
        echo "【 BUCKETS S3 POTENCIALES 】"
        echo "─────────────────────────────────"
        BUCKETS=("$dominio" "${dominio//./-}" "assets.$dominio" "static.$dominio" "media.$dominio" "uploads.$dominio" "files.$dominio" "cdn.$dominio" "images.$dominio" "downloads.$dominio" "public.$dominio" "bucket.$dominio" "s3.$dominio" "storage.$dominio" "backup.$dominio")
        
        for bucket in "${BUCKETS[@]}"; do
            local s3_url="https://${bucket}.s3.amazonaws.com"
            local response=$(timeout 5 curl -s -I "$s3_url" 2>/dev/null | head -1)
            
            if [[ "$response" == *"200 OK"* ]] || [[ "$response" == *"403 Forbidden"* ]]; then
                echo "  ▪ $s3_url [RESPONDE]"
                ACTIVOS_CAZADOS["s3_${bucket}"]="respondiendo"
                ACTIVOS_MONETIZABLES["s3_${bucket}"]="almacenamiento_cloud"
                PUNTAJE_CAZA=$((PUNTAJE_CAZA + 200))
                
                if [[ "$response" == *"200 OK"* ]]; then
                    echo "    ⚠️  BUCKET PÚBLICO DETECTADO - MATERIALIZABLE"
                    ACTIVOS_MONETIZABLES["s3_${bucket}"]="publico_explotable"
                    PUNTAJE_CAZA=$((PUNTAJE_CAZA + 500))
                fi
            fi
        done
        echo ""
    } >> "$log_file"
    
    # Buscar Azure Blobs
    log "INFO" "Buscando Azure Blobs..."
    {
        echo "【 AZURE BLOBS POTENCIALES 】"
        echo "─────────────────────────────────"
        AZURE_BLOBS=("$dominio" "${dominio//./}" "${dominio//./-}" "assets" "static" "media" "public")
        
        for blob in "${AZURE_BLOBS[@]}"; do
            local azure_url="https://${blob}.blob.core.windows.net/"
            if timeout 5 curl -s -I "$azure_url" 2>/dev/null | grep -q "Server: Microsoft"; then
                echo "  ▪ $azure_url [RESPONDE]"
                ACTIVOS_CAZADOS["azure_${blob}"]="respondiendo"
                ACTIVOS_MONETIZABLES["azure_${blob}"]="almacenamiento_azure"
                PUNTAJE_CAZA=$((PUNTAJE_CAZA + 200))
            fi
        done
        echo ""
    } >> "$log_file"
    
    log "INFO" "Caza en nube completada: $log_file"
}

# ★██████████████████████████████████████████████████████████████████████████★
# ★ FUNCIÓN: MATERIALIZACIÓN DE ACTIVOS - EXTRACCIÓN DE DATOS
# ★██████████████████████████████████████████████████████████████████████████★

materializar_activos() {
    local dominio="$1"
    local log_file="${LOG_DIR}/materializacion_${dominio}.log"
    
    log "HIT" "Materializando activos: ${BLANCO}$dominio${NC}"
    
    {
        echo "★═══════════════════════════════════════════════════════════════★"
        echo "★ MATERIALIZACIÓN DE ACTIVOS - $(date)"
        echo "★ DOMINIO: $dominio"
        echo "★═══════════════════════════════════════════════════════════════★"
        echo ""
    } > "$log_file"
    
    # Extraer URLs (http y https)
    log "INFO" "Extrayendo URLs del dominio..."
    {
        echo "【 URLs ENCONTRADAS 】"
        echo "─────────────────────────────────"
        
        for proto in http https; do
            local content=$(timeout 10 curl -s -L "${proto}://${dominio}" 2>/dev/null || echo "")
            if [ -n "$content" ]; then
                echo "$content" | grep -Eo '(https?://[^"'"'"'<> ]+)' | sort -u | while read -r url; do
                    if [ -n "$url" ]; then
                        echo "  ▪ $url"
                        ACTIVOS_CAZADOS["url_${url:0:100}"]="materializado"
                        PUNTAJE_CAZA=$((PUNTAJE_CAZA + 2))
                    fi
                done
            fi
        done
        echo ""
    } >> "$log_file"
    
    # Extraer emails
    log "INFO" "Extrayendo direcciones email..."
    {
        echo "【 EMAILS DETECTADOS 】"
        echo "─────────────────────────────────"
        
        local content=$(timeout 10 curl -s -L "http://${dominio}" 2>/dev/null || timeout 10 curl -s -L "https://${dominio}" 2>/dev/null || echo "")
        
        if [ -n "$content" ]; then
            echo "$content" | grep -Eo '[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}' | sort -u | while read -r email; do
                if [ -n "$email" ]; then
                    echo "  ▪ $email"
                    ACTIVOS_CAZADOS["email_${email}"]="materializado"
                    ACTIVOS_VALIDADOS["email_${email}"]="potencial"
                    PUNTAJE_CAZA=$((PUNTAJE_CAZA + 25))
                fi
            done
        fi
        echo ""
    } >> "$log_file"
    
    # Extraer números telefónicos (patrones comunes)
    log "INFO" "Extrayendo números telefónicos..."
    {
        echo "【 TELÉFONOS DETECTADOS 】"
        echo "─────────────────────────────────"
        
        local content=$(timeout 10 curl -s -L "http://${dominio}" 2>/dev/null || timeout 10 curl -s -L "https://${dominio}" 2>/dev/null || echo ""
