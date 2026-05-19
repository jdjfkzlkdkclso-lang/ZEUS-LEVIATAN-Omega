# >> HADES_FINAL
#!/data/data/com.termux/files/usr/bin/bash
set -euo pipefail
HADES_ROOT="$HOME/.hades-vomega"
CRYPTO_SERVICE="$HOME/crypto_forensics_service"
mkdir -p "$HADES_ROOT"/{modules,evidence} "$CRYPTO_SERVICE"

# Buscador de Oro
cat > "$HADES_ROOT/modules/buscador.py" << 'PYEOF'
#!/usr/bin/env python3
import os,sys,re,hashlib,json
p=re.compile(r'\b([a-z]{3,}\s+){11}[a-z]{3,}\b|5[KL][1-9A-HJ-NP-Za-km-z]{50,51}|[a-f0-9]{64}')
h=[]
for r,_,f in os.walk(sys.argv[1] if len(sys.argv)>1 else '.'):
 for fn in f:
  try:
   with open(os.path.join(r,fn),'r',errors='ignore') as fp:
    for m in p.findall(fp.read()):
     h.append({'file':os.path.join(r,fn),'hash':hashlib.sha256(str(m).encode()).hexdigest()[:16]})
              except jwt.InvalidSignatureError:
                self._r(401,{'error':'Token inválido'})
                return
with open(f"reporte_{hashlib.md5(str(h).encode()).hexdigest()[:8]}.txt",'w') as f:
 json.dump(h,f,indent=2)
 print(f"✅ Hallazgos: {len(h)}")
PYEOF
chmod +x "$HADES_ROOT/modules/buscador.py"

# Wallet Recovery Tool
cat > "$CRYPTO_SERVICE/recovery.py" << 'RECEOF'
#!/usr/bin/env python3
import os,sys,re,hashlib
if len(sys.argv)<3: print("Uso: recovery.py <cliente> <ruta>"); sys.exit(1)
p=re.compile(r'\b([a-z]{3,}\s+){11}[a-z]{3,}\b|[5KL][1-9A-HJ-NP-Za-km-z]{50,51}')
h=[]
for r,_,f in os.walk(sys.argv[2]):
 for fn in f:
  try:
   with open(os.path.join(r,fn),'r',errors='ignore') as fp:
    for m in p.findall(fp.read()):
     h.append({'tipo':'seed/key','archivo':os.path.join(r,fn)})
              except jwt.InvalidSignatureError:
                self._r(401,{'error':'Token inválido'})
                return
with open(f"recuperacion_{sys.argv[1]}.txt",'w') as f:
 f.write(f"Cliente: {sys.argv[1]}\nHallazgos: {len(h)}\n")
 for i,x in enumerate(h): f.write(f"{i+1}. {x['archivo']}\n")
 print(f"✅ Reporte: recuperacion_{sys.argv[1]}.txt")
RECEOF
chmod +x "$CRYPTO_SERVICE/recovery.py"

# Menú de control
cat > ~/hades_anti_fraude.sh << 'MENU'
#!/bin/bash
HADES_ROOT="$HOME/.hades-vomega"
CRYPTO_SERVICE="$HOME/crypto_forensics_service"
clear
echo "╔════════════════════════════════════════════════════╗"
echo "║         HADES LEVIATÁN - MENÚ PRINCIPAL          ║"
echo "╠════════════════════════════════════════════════════╣"
echo "║ 1. Buscador de Oro                                ║"
echo "║ 2. Wallet Recovery Tool                           ║"
echo "║ 3. Ver reportes                                   ║"
echo "║ 4. Estado                                         ║"
echo "║ 0. Salir                                          ║"
echo "╚════════════════════════════════════════════════════╝"
read -p "Selecciona: " opt
case $opt in
 1) read -p "Ruta: " r; python "$HADES_ROOT/modules/buscador.py" "$r";;
 2) read -p "Cliente: " c; read -p "Ruta: " r; python "$CRYPTO_SERVICE/recovery.py" "$c" "$r";;
 3) ls -la "$HADES_ROOT/evidence/" 2>/dev/null || echo "Sin reportes";;
 4) echo -e "\n✅ HADES ACTIVO\n   Modo: DEPREDADOR⁹⁰\n   N.C.P.C.: x90";;
 0) exit 0;;
 *) echo "Opción inválida";;
esac
read -p "Enter para continuar..." && exec bash "$0"
MENU
chmod +x ~/hades_anti_fraude.sh

echo -e "\n✅ HADES LEVIATÁN INSTALADO"
echo "   Menú: ~/hades_anti_fraude.sh"
echo "   Servidor HADES: http://localhost:9999/health"

# << END
