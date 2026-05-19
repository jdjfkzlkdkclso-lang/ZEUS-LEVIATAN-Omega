const { execSync } = require('child_process');

try {
    const core = JSON.parse(execSync('../bin/hades_engine').toString());
    const forensic = JSON.parse(execSync('python3 forensic.py').toString());
    
    console.log("\n--- RESULTADO DE EJECUCIÓN DEPREDADOR⁹⁰ ---");
    console.log(`[+] PREDICCIÓN ORÁCULO: ${core.oracle.toFixed(4)}`);
    console.log(`[+] ESTADO CUÁNTICO: ${core.quantum.toFixed(6)}`);
    console.log(`[+] FIRMA GENERADA: ${forensic.yara}`);
    console.log("------------------------------------------");
} catch (e) { console.log("FALLA CRÍTICA EN NÚCLEO"); }
