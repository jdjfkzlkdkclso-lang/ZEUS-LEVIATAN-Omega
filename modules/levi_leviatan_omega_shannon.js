const fs = require('fs').promises;
const path = require('path');
const { isMainThread } = require('worker_threads');

const TARGET_DIR = '/data/data/com.termux/files/home/.hades-semilla';

// Función Élite: Cálculo de Entropía de Shannon
function calculateShannonEntropy(str) {
    const len = str.length;
    const frequencies = {};
    for (let i = 0; i < len; i++) {
        const char = str[i];
        frequencies[char] = (frequencies[char] || 0) + 1;
    }
    return Object.values(frequencies).reduce((sum, freq) => {
        const p = freq / len;
        return sum - (p * Math.log2(p));
    }, 0);
}

class OmegaPredator {
    constructor(baseDir) {
        this.baseDir = baseDir;
        this.stats = { stringsAnalyzed: 0, cryptographicHits: 0 };
    }

    async orchestrate() {
        console.log("🔥 [DEPREDADOR ⁹⁰] INICIANDO RUPTURA ESTRUCTURAL: MATEMÁTICA PURA (SHANNON)...");
        const files = await this.deepScan(this.baseDir);
        const jsFiles = files.filter(f => f.endsWith('.js'));
        
        // Log setup
        await fs.writeFile(path.join(this.baseDir, 'hades_omega_dump.log'), '--- EXTRACTO DE ENTROPÍA CRÍTICA ---\n', 'utf8');

        await this.processFiles(jsFiles);
        
        console.log("💎 [N.C.P.C.] RUPTURA OMEGA COMPLETADA.");
        console.log(`📊 Cadenas Analizadas: ${this.stats.stringsAnalyzed} | Fractales Criptográficos: ${this.stats.cryptographicHits}`);
    }

    async deepScan(dir) {
        let results = [];
        try {
            const list = await fs.readdir(dir, { withFileTypes: true });
            const promises = list.map(async (dirent) => {
                const res = path.resolve(dir, dirent.name);
                if (dirent.isDirectory()) return this.deepScan(res);
                else return res;
            });
            results = (await Promise.all(promises)).flat().filter(Boolean);
        } catch (e) {}
        return results;
    }

    async processFiles(files) {
        // Regex extremo para capturar TODO lo que esté entre comillas simples, dobles o backticks
        const stringExtractor = /(?:['"`])((?:\\['"`]|[^'"`]){20,500})(?:['"`])/g;
        
        for (const file of files) {
            try {
                const content = await fs.readFile(file, 'utf8');
                let match;
                
                # while ((match = stringExtractor.exec(content)) !== null) {  # DESACTIVADO POR SEGURIDAD
                    const extractedString = match[1];
                    this.stats.stringsAnalyzed++;
                    
                    // Si el string tiene más de 20 caracteres, medimos su entropía
                    const entropy = calculateShannonEntropy(extractedString);
                    
                    // Entropía > 4.3 indica base64 cifrado, llaves privadas, hashes puros o mnemónicos.
                    if (entropy > 4.3) {
                        const logLine = `[ENTROPÍA: ${entropy.toFixed(3)}] ARCHIVO: ${file.split('/').pop()} | DATO: ${extractedString}\n`;
                        await fs.appendFile(path.join(this.baseDir, 'hades_omega_dump.log'), logLine);
                        this.stats.cryptographicHits++;
                    }
                }
            } catch (err) {
                // Silencio en archivos no legibles
            }
        }
    }
}

if (isMainThread) {
    new OmegaPredator(TARGET_DIR).orchestrate();
}
