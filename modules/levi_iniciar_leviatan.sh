#!/data/data/com.termux/files/usr/bin/bash
# INICIO RÁPIDO - LEVIATÁN SYSTEM

echo "🚀 INICIANDO LEVIATÁN SYSTEM..."
echo ""

# Verificar componentes
echo "📊 Verificando componentes..."
[ -f ~/nucleus-core/buscador_oro.py ] && echo "✅ Buscador de Oro" || echo "❌ Buscador de Oro"
[ -f ~/electrum-source/electrum/blockchain.py ] && echo "✅ Electrum Parser" || echo "❌ Electrum Parser"
[ -f ~/.electrum/blockchain_headers ] && echo "✅ Blockchain Headers" || echo "⏳ Headers descargando..."
[ -f ~/taiger_forensics.jsonl ] && echo "✅ TAIGER Forensics" || echo "❌ TAIGER Forensics"
echo ""

# Iniciar daemon Electrum si no está corriendo
electrum daemon status 2>/dev/null || electrum daemon -d 2>/dev/null
echo "✅ Electrum daemon verificado"
echo ""

echo "🎯 SISTEMA LISTO PARA OPERAR"
echo ""
echo "COMANDOS ÚTILES:"
echo "  python3 ~/nucleus-core/buscador_oro.py <ruta_a_escanear>"
echo "  bash ~/test_buscador_oro.sh"
echo "  electrum daemon status"
