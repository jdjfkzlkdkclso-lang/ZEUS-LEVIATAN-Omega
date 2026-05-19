const { execSync } = require('child_process');
const path = require('path');

console.log("\n[LEVIATHAN] Ejecución Secuencial Rápida...");
const modules = ['agi/core.py', 'oracle/predictor.py', 'quantum/optimizer.py'];

modules.forEach(mod => {
    try {
        const scriptPath = path.join(__dirname, '..', mod);
        const output = execSync(`python3 ${scriptPath}`, { stdio: 'pipe' }).toString().trim();
        console.log(` ⚡ ${output}`);
    } catch (error) {
        console.error(` ❌ Fallo en: ${mod}`);
    }
});
console.log("[LEVIATHAN] Integración matemática optimizada completada.\n");
