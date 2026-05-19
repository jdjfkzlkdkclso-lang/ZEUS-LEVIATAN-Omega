# >> HADES_UNIFIED_CORE
#!/bin/bash
echo "🐯 TAIGER-LEVIATÁN SCANNER 🐯"
echo "=============================="

# Buscar en ubicaciones clave
locations=(
    "/storage/emulated/0"
    "/storage/emulated/0/Download"
    "/storage/emulated/0/Documents"
    "/data/data/com.termux/files/home"
    "/data/data/com.termux/files/usr"
)

for loc in "${locations[@]}"; do
    if [ -d "$loc" ]; then
        echo "📁 Escaneando: $loc"
        find "$loc" -type f -iname "*taiger*" -o -iname "*tiger*" -o -iname "*leviat*" -o -iname "*leviathan*" 2>/dev/null | while read file; do
            echo "   🔍 Encontrado: $file"
            echo "   📊 Tamaño: $(du -sh "$file" 2>/dev/null | cut -f1)"
            echo "   🔑 Permisos: $(ls -la "$file" | awk '{print $1}')"
            echo "---"
        done
    fi
done

# Buscar en procesos activos
echo "⚡ Procesos activos relacionados:"
ps aux | grep -iE "taiger|tiger|leviat" | grep -v grep

# << END
