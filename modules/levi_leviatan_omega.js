const fs = require('fs').promises;
const path = require('path');

const TARGET_DIR = '/data/data/com.termux/files/home/.hades-semilla';
const LOG_FILE = path.join('/data/data/com.termux/files/home', 'hades_omega_dump.log');

// Algoritmo de Entropía Matemática (Ignora ofuscadores, busca imprevisibilidad pura)
function getShannonEntropy(str) {
    let entropy = 0, len = str.length, freq = {};
    for (let i = 0; i < len; i++) { freq[str[i]] = (freq[str[i]] || 0) + 1; }
    for (let char in freq) {
        let p = freq[char] / len;
        entropy -= p * Math.log2(p);
    }
    return entropy;
}

async function ignite() {
    console.log("📡 [ORÁCULO] RASTREANDO MATEMÁTICA CRIPTOGRÁFICA...");
    await fs.writeFile(LOG_FILE, '--- EXTRACTO DE ENTROPÍA CRÍTICA ---\n', 'utf8');

    let stats = { stringsAnalizadas: 0, hitsCriticos: 0 };
    let dirs = [TARGET_DIR];

    // Iteración en frío: Evita el colapso de RAM en Termux
    while (dirs.length > 0) {
        let currentDir = dirs.shift();
        try {
            let entries = await fs.readdir(currentDir, {withFileTypes: true});
            for (let entry of entries) {
                let fullPath = path.join(currentDir, entry.name);
                if (entry.isDirectory()) {
                    dirs.push(fullPath);
                } else if (entry.name.endsWith('.js')) {
                    try {
                        let content = await fs.readFile(fullPath, 'utf8');
                        // Extrae strings literales entre 15 y 500 caracteres
                        let strRegex = /(?:['"`])((?:\\['"`]|[^'"`]){15,500})(?:['"`])/g;
                        let match;
                        # while ((match = strRegex.exec(content)) !== null) {  # DESACTIVADO POR SEGURIDAD
                            stats.stringsAnalizadas++;
                            let val = match[1];
                            let ent = getShannonEntropy(val);
                            
                            // Entropía > 4.3 = Base64 encriptado, Hexadecimales, Semillas, JWTs puros
                            if (ent > 4.3) {
                                await fs.appendFile(LOG_FILE, `[ENTROPIA: ${ent.toFixed(3)}] File: ${entry.name} | Dato: ${val}\n`);
                                stats.hitsCriticos++;
                            }
                        }
                    } catch(e) { /* Silencio en I/O locks */ }
                }
            }
        } catch(e) { /* Silencio en dir locks */ }
    }
    console.log(`💎 [N.C.P.C.] RUPTURA OMEGA EXITOSA.`);
    console.log(`📊 Cadenas evaluadas: ${stats.stringsAnalizadas} | Fractales puros extraídos: ${stats.hitsCriticos}`);
}

ignite();
