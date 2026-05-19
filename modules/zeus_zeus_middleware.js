const fs = require('fs');
const { execSync } = require('child_process');
const path = require('path');

const HOME = process.env.HOME;
const AGENTS_PATH = path.join(HOME, '.leviatan_core', 'vault', 'agents');

console.log('[ZEUS] Middleware activo. Vigilando cambios en prompts...');

fs.watch(AGENTS_PATH, { recursive: true }, (event, filename) => {
    if (!filename) return;
    console.log(`[WATCH] Cambio detectado en ${filename}. Reconstruyendo modelo en 5s...`);
    
    setTimeout(() => {
        try {
            const modelfile = ['FROM deepseek-v2', 'SYSTEM """'];
            const files = fs.readdirSync(AGENTS_PATH).slice(0, 10);
            files.forEach(f => {
                const content = fs.readFileSync(path.join(AGENTS_PATH, f), 'utf8').substring(0, 2000);
                modelfile.push(`\n--- ${f} ---\n${content}`);
            });
            modelfile.push('"""', 'PARAMETER temperature 0.1', 'PARAMETER num_ctx 32768');
            
            fs.writeFileSync('/tmp/zeus_rebuild.modelfile', modelfile.join('\n'));
            execSync('ollama create Zeus-Agent -f /tmp/zeus_rebuild.modelfile', { stdio: 'inherit' });
            console.log('[ZEUS] Modelo reconstruido automáticamente.');
        } catch (e) {
            console.error('[ZEUS] Error en reconstrucción:', e.message);
        }
    }, 5000);
});

// Mantener vivo
setInterval(() => {}, 1000);
