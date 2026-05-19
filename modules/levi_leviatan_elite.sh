#!/bin/bash
# █▀▄ █░█ █▀▄ █▀▀ █▀█ █░█ █▀█   █░█ █▀▀ █▄░█ █▀▀ █▀█ █▄░█   █▄▀ ██▄ ▀▄▀ █ █░▀█ █▄█ ██▄ █░▀█ █▄█ █▀▄ █▀█ █░▀░█ ██▄
# LEVIATÁN HUNT v9.3 ELITE - MATERIALIZACIÓN COMPLETA
# EJECUCIÓN: bash leviatan_elite.sh <dominio>

if [[ ! "$BASH_VERSION" ]]; then
    echo -e "\033[0;31m[✗] Use: bash $0 <dominio>\033[0m"
    exit 1
fi

# CONFIGURACIÓN
DOMINIO=$(echo "$1" | sed -E 's#https?://##g' | sed -E 's#/.*##g' | sed -E 's#[^a-zA-Z0-9.-]##g')
[ -z "$DOMINIO" ] && echo "Uso: bash $0 dominio.com" && exit 1

FECHA=$(date +"%Y%m%d_%H%M%S")
LOG_DIR="./hunt_${DOMINIO}_${FECHA}"
mkdir -p "$LOG_DIR"
REPORTE="$LOG_DIR/reporte_completo.txt"

# COLORES
ROJO='\033[0;31m'; VERDE='\033[0;32m'; AMARILLO='\033[1;33m'; AZUL='\033[0;34m'; MAGENTA='\033[0;35m'; CIAN='\033[0;36m'; BLANCO='\033[1;37m'; NC='\033[0m'

# BANNER
clear
echo -e "${MAGENTA}"
echo "╔══════════════════════════════════════════════════════════════════╗"
echo "║              ▀▄   ▄▀    LEVIATÁN ELITE v9.3                     ║"
echo "║         █▀▄ █░█ █▀▄ █▀▀ █▀█ █░█ █▀█ █▄▀ ██▄ ▀▄▀ █               ║"
echo "║         █░█ █▀█ █▀█ █▄▄ █▄█ █▄█ █▀▄ █░█ █▄█ █░▀█ █▄█             ║"
echo "║                    MATERIALIZACIÓN DE ACTIVOS                   ║"
echo "╚══════════════════════════════════════════════════════════════════╝"
echo -e "${NC}"

echo "⚡ OBJETIVO: $BLANCO$DOMINIO$NC"
echo "⚡ LOGS: $BLANCO$LOG_DIR$NC"
echo ""

# FUNCIÓN DE LOGGING
log() { echo -e "${CIAN}[$(date +%H:%M:%S)]${NC} $1"; }
escribir() { echo "$1" >> "$REPORTE"; echo -e "$1"; }

# INICIO DEL REPORTE
{
    echo "═══════════════════════════════════════════════════════════════════"
    echo "LEVIATÁN HUNT v9.3 ELITE - REPORTE DE MATERIALIZACIÓN"
    echo "FECHA: $(date)"
    echo "DOMINIO: $DOMINIO"
    echo "═══════════════════════════════════════════════════════════════════"
    echo ""
} > "$REPORTE"

# ---------------------------------------------------------------------------- #
# FASE 1: SUPERFICIE DIGITAL (DNS, WHOIS, SSL)
# ---------------------------------------------------------------------------- #
log "${VERDE}FASE 1:${NC} Escaneando superficie digital..."

escribir "\n📡【 REGISTROS DNS 】"
escribir "──────────────────────"

# A Records
IPS=$(dig +short A "$DOMINIO" 2>/dev/null | grep -E '^[0-9]')
if [ -n "$IPS" ]; then
    while read -r ip; do
        escribir "  ▪ A: $ip"
    done <<< "$IPS"
fi

# MX Records
MXS=$(dig +short MX "$DOMINIO" 2>/dev/null | sort -n)
if [ -n "$MXS" ]; then
    while read -r mx; do
        escribir "  ▪ MX: $mx"
    done <<< "$MXS"
fi

# NS Records
NSS=$(dig +short NS "$DOMINIO" 2>/dev/null)
if [ -n "$NSS" ]; then
    while read -r ns; do
        escribir "  ▪ NS: $ns"
    done <<< "$NSS"
fi

# TXT Records
TXTS=$(dig +short TXT "$DOMINIO" 2>/dev/null)
if [ -n "$TXTS" ]; then
    escribir ""
    while read -r txt; do
        [ -n "$txt" ] && escribir "  ▪ TXT: ${txt:0:100}..."
    done <<< "$TXTS"
fi

# WHOIS (si está instalado)
if command -v whois &>/dev/null; then
    escribir "\n📋【 WHOIS 】"
    escribir "──────────────────────"
    whois "$DOMINIO" 2>/dev/null | grep -E "Registrar:|Creation Date:|Expiry Date:|Name Server:|Registrant|Admin|Tech" | head -15 | sed 's/^/  ▪ /' >> "$REPORTE"
else
    escribir "\n⚠️ whois no instalado (apt install whois para más información)"
fi

# SSL Certificate
if command -v openssl &>/dev/null; then
    escribir "\n🔒【 CERTIFICADO SSL 】"
    escribir "──────────────────────"
    echo | timeout 5 openssl s_client -servername "$DOMINIO" -connect "${DOMINIO}:443" 2>/dev/null | openssl x509 -text 2>/dev/null | grep -E "Subject:|Issuer:|Not Before:|Not After:" | head -10 | sed 's/^/  ▪ /' >> "$REPORTE" || escribir "  ▪ SSL no disponible"
fi

# ---------------------------------------------------------------------------- #
# FASE 2: SUBDOMINIOS Y ACTIVOS ENCONTRADOS
# ---------------------------------------------------------------------------- #
log "${VERDE}FASE 2:${NC} Buscando subdominios activos..."

escribir "\n🌐【 SUBDOMINIOS ACTIVOS 】"
escribir "──────────────────────────────"

SUBS=("www" "mail" "ftp" "blog" "portal" "test" "dev" "api" "secure" "mobile" "staging" "demo" "shop" "store" "cpanel" "webmail" "server" "mailserver" "pop" "smtp" "imap" "cloud" "aws" "azure" "gcp" "admin" "backup" "dns" "mail2" "mx" "ns1" "ns2" "vps" "vpn")
ENCONTRADOS=0

for sub in "${SUBS[@]}"; do
    if host "${sub}.${DOMINIO}" &>/dev/null; then
        escribir "  🟢 ${sub}.${DOMINIO} [ACTIVO]"
        ENCONTRADOS=$((ENCONTRADOS + 1))
    fi
done

[ $ENCONTRADOS -eq 0 ] && escribir "  ▪ No se encontraron subdominios"

# ---------------------------------------------------------------------------- #
# FASE 3: BUCKETS S3 (MONETIZABLES - CRÍTICO)
# ---------------------------------------------------------------------------- #
log "${VERDE}FASE 3:${NC} Detectando buckets S3 públicos (MONETIZABLES)..."

escribir "\n☁️【 BUCKETS S3 - POTENCIALMENTE MONETIZABLES 】"
escribir "────────────────────────────────────────────"

BUCKETS=("$DOMINIO" "${DOMINIO//./-}" "assets.$DOMINIO" "media.$DOMINIO" "static.$DOMINIO" "uploads.$DOMINIO" "files.$DOMINIO" "backup.$DOMINIO" "data.$DOMINIO" "dev.$DOMINIO" "test.$DOMINIO" "prod.$DOMINIO" "public.$DOMINIO" "private.$DOMINIO" "downloads.$DOMINIO" "images.$DOMINIO" "img.$DOMINIO" "css.$DOMINIO" "js.$DOMINIO" "cdn.$DOMINIO")
S3_ENCONTRADOS=0

for bucket in "${BUCKETS[@]}"; do
    s3_url="https://${bucket}.s3.amazonaws.com"
    response=$(timeout 5 curl -s -I "$s3_url" 2>/dev/null)
    if [[ "$response" == *"200 OK"* ]] || [[ "$response" == *"403"* ]]; then
        escribir "  🟢 $s3_url [RESPONDE]"
        S3_ENCONTRADOS=$((S3_ENCONTRADOS + 1))
        
        if [[ "$response" == *"200 OK"* ]]; then
            escribir "     ⚠️⚠️⚠️ BUCKET PÚBLICO (LISTABLE) - CRÍTICO ⚠️⚠️⚠️"
            # Intentar listar contenido
            contenido=$(timeout 5 curl -s "$s3_url" 2>/dev/null | grep -Eo '<Key>[^<]+</Key>' | head -5 | sed 's/<Key>//g' | sed 's/<\/Key>//g' | sed 's/^/        📄 /')
            if [ -n "$contenido" ]; then
                escribir "        PRIMEROS ARCHIVOS:"
                echo "$contenido" >> "$REPORTE"
            fi
        fi
    fi
done

[ $S3_ENCONTRADOS -eq 0 ] && escribir "  ▪ No se encontraron buckets S3 públicos"

# ---------------------------------------------------------------------------- #
# FASE 4: AZURE BLOBS (MONETIZABLES)
# ---------------------------------------------------------------------------- #
log "${VERDE}FASE 4:${NC} Detectando Azure Blobs públicos..."

escribir "\n☁️【 AZURE BLOBS - POTENCIALMENTE MONETIZABLES 】"
escribir "──────────────────────────────────────────────"

BLOBS=("$DOMINIO" "${DOMINIO//./-}" "assets" "media" "public" "private" "data" "backup" "files" "uploads" "$DOMINIO" "static")
BLOB_ENCONTRADOS=0

for blob in "${BLOBS[@]}"; do
    azure_url="https://${blob}.blob.core.windows.net"
    if timeout 5 curl -s -I "$azure_url" 2>/dev/null | grep -q "200\|403\|404"; then
        escribir "  🟢 $azure_url [RESPONDE]"
        BLOB_ENCONTRADOS=$((BLOB_ENCONTRADOS + 1))
    fi
done

[ $BLOB_ENCONTRADOS -eq 0 ] && escribir "  ▪ No se encontraron Azure Blobs públicos"

# ---------------------------------------------------------------------------- #
# FASE 5: GOOGLE CLOUD STORAGE (MONETIZABLES)
# ---------------------------------------------------------------------------- #
log "${VERDE}FASE 5:${NC} Detectando Google Cloud Storage buckets..."

escribir "\n☁️【 GOOGLE CLOUD STORAGE 】"
escribir "────────────────────────────"

GCS_BUCKETS=("$DOMINIO" "${DOMINIO//./-}" "assets.$DOMINIO" "media.$DOMINIO" "static.$DOMINIO" "$DOMINIO-assets" "$DOMINIO-media")
GCS_ENCONTRADOS=0

for bucket in "${GCS_BUCKETS[@]}"; do
    gcs_url="https://storage.googleapis.com/${bucket}/"
    if timeout 5 curl -s -I "$gcs_url" 2>/dev/null | grep -q "200\|403"; then
        escribir "  🟢 $gcs_url [RESPONDE]"
        GCS_ENCONTRADOS=$((GCS_ENCONTRADOS + 1))
    fi
done

[ $GCS_ENCONTRADOS -eq 0 ] && escribir "  ▪ No se encontraron buckets GCS públicos"

# ---------------------------------------------------------------------------- #
# FASE 6: EXTRACCIÓN DE EMAILS (CONTACTOS)
# ---------------------------------------------------------------------------- #
log "${VERDE}FASE 6:${NC} Extrayendo direcciones email..."

escribir "\n📧【 EMAILS ENCONTRADOS 】"
escribir "───────────────────────────"

content=$(timeout 10 curl -s -L "http://${DOMINIO}" 2>/dev/null || timeout 10 curl -s -L "https://${DOMINIO}" 2>/dev/null || echo "")
EMAILS=0

if [ -n "$content" ]; then
    echo "$content" | grep -Eo '[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}' | sort -u | while read -r email; do
        escribir "  ▪ $email"
        EMAILS=$((EMAILS + 1))
    done
fi

[ $EMAILS -eq 0 ] && escribir "  ▪ No se encontraron emails en la página principal"

# ---------------------------------------------------------------------------- #
# FASE 7: EXTRACCIÓN DE TELÉFONOS
# ---------------------------------------------------------------------------- #
log "${VERDE}FASE 7:${NC} Extrayendo números telefónicos..."

escribir "\n📞【 TELÉFONOS ENCONTRADOS 】"
escribir "────────────────────────────"

TELEFONOS=0
if [ -n "$content" ]; then
    echo "$content" | grep -Eo '(\+[0-9]{1,3}[0-9]{6,14}|[0-9]{3}[-. ][0-9]{3}[-. ][0-9]{4}|\([0-9]{3}\)[0-9]{3}-[0-9]{4})' | sort -u | while read -r tel; do
        escribir "  ▪ $tel"
        TELEFONOS=$((TELEFONOS + 1))
    done
fi

[ $TELEFONOS -eq 0 ] && escribir "  ▪ No se encontraron teléfonos en la página principal"

# ---------------------------------------------------------------------------- #
# FASE 8: EXTRACCIÓN DE URLs Y RECURSOS
# ---------------------------------------------------------------------------- #
log "${VERDE}FASE 8:${NC} Extrayendo URLs y recursos..."

escribir "\n🔗【 URLs ENCONTRADAS 】"
escribir "────────────────────────"

URLS=0
if [ -n "$content" ]; then
    echo "$content" | grep -Eo '(https?://[^"'"'"'<> )]+)' | sort -u | head -20 | while read -r url; do
        escribir "  ▪ $url"
        URLS=$((URLS + 1))
    done
fi

[ $URLS -eq 0 ] && escribir "  ▪ No se encontraron URLs"

# ---------------------------------------------------------------------------- #
# FASE 9: ANÁLISIS DE HEADERS HTTP
# ---------------------------------------------------------------------------- #
log "${VERDE}FASE 9:${NC} Analizando headers HTTP/HTTPS..."

escribir "\n📋【 HEADERS HTTP 】"
escribir "────────────────────"
timeout 5 curl -sI "http://${DOMINIO}" 2>/dev/null | head -20 | sed 's/^/  ▪ /' >> "$REPORTE" || escribir "  ▪ HTTP no responde"

escribir "\n📋【 HEADERS HTTPS 】"
escribir "────────────────────"
timeout 5 curl -sI "https://${DOMINIO}" 2>/dev/null | head -20 | sed 's/^/  ▪ /' >> "$REPORTE" || escribir "  ▪ HTTPS no responde"

# ---------------------------------------------------------------------------- #
# FASE 10: TECNOLOGÍAS DETECTADAS (basado en headers)
# ---------------------------------------------------------------------------- #
log "${VERDE}FASE 10:${NC} Detectando tecnologías..."

escribir "\n⚙️【 TECNOLOGÍAS DETECTADAS 】"
escribir "────────────────────────────"

headers=$(timeout 5 curl -sI "https://${DOMINIO}" 2>/dev/null)
if [ -n "$headers" ]; then
    echo "$headers" | grep -i "server:" | sed 's/^/  ▪ /' >> "$REPORTE"
    echo "$headers" | grep -i "x-powered-by:" | sed 's/^/  ▪ /' >> "$REPORTE"
    echo "$headers" | grep -i "x-generator:" | sed 's/^/  ▪ /' >> "$REPORTE"
    echo "$headers" | grep -i "cf-ray:" | sed 's/^/  ▪ Cloudflare detectado/' >> "$REPORTE"
else
    escribir "  ▪ No se pudo detectar tecnologías"
fi

# ---------------------------------------------------------------------------- #
# RESUMEN Y PUNTAJE DE MONETIZACIÓN
# ---------------------------------------------------------------------------- #
log "${VERDE}FASE FINAL:${NC} Generando resumen y puntaje..."

PUNTAJE_MONETIZACION=$((S3_ENCONTRADOS * 5 + BLOB_ENCONTRADOS * 4 + GCS_ENCONTRADOS * 3 + EMAILS * 2 + TELEFONOS + ENCONTRADOS))

escribir "\n═══════════════════════════════════════════════════════════════════"
escribir "📊【 RESUMEN DE MATERIALIZACIÓN 】"
escribir "═══════════════════════════════════════════════════════════════════"
escribir ""
escribir "  DOMINIO:          $DOMINIO"
escribir "  FECHA:             $(date)"
escribir "  SUBDOMINIOS:       $ENCONTRADOS activos"
escribir "  BUCKETS S3:        $S3_ENCONTRADOS"
escribir "  AZURE BLOBS:       $BLOB_ENCONTRADOS"
escribir "  GCS BUCKETS:       $GCS_ENCONTRADOS"
escribir "  EMAILS:            $EMAILS"
escribir "  TELÉFONOS:         $TELEFONOS"
escribir "  URLs extraídas:    $URLS"
escribir ""
escribir "  PUNTAJE MONETIZACIÓN: $PUNTAJE_MONETIZACION puntos"
escribir "  (Basado en activos críticos encontrados)"
escribir ""
escribir "  LOGS COMPLETOS:    $REPORTE"
escribir "═══════════════════════════════════════════════════════════════════"

# Mostrar resumen en pantalla
echo ""
echo -e "${MAGENTA}═══════════════════════════════════════════════════════════════════${NC}"
echo -e "${BLANCO}📊 RESUMEN DE MATERIALIZACIÓN${NC}"
echo -e "${MAGENTA}═══════════════════════════════════════════════════════════════════${NC}"
echo -e "  ${CIAN}DOMINIO:${NC}          $DOMINIO"
echo -e "  ${CIAN}SUBDOMINIOS:${NC}       $ENCONTRADOS activos"
echo -e "  ${CIAN}BUCKETS S3:${NC}        $S3_ENCONTRADOS"
echo -e "  ${CIAN}AZURE BLOBS:${NC}       $BLOB_ENCONTRADOS"
echo -e "  ${CIAN}GCS BUCKETS:${NC}       $GCS_ENCONTRADOS"
echo -e "  ${CIAN}EMAILS:${NC}            $EMAILS"
echo -e "  ${CIAN}PUNTAJE:${NC}            ${AMARILLO}$PUNTAJE_MONETIZACION puntos${NC}"
echo -e "${MAGENTA}═══════════════════════════════════════════════════════════════════${NC}"
echo -e "${VERDE}✅ Reporte completo:${NC} $REPORTE"
echo -e "${MAGENTA}═══════════════════════════════════════════════════════════════════${NC}"
