const { execSync } = require('child_process');
const fs = require('fs');
const path = require('path');

const CONFIG = {
    source: '/sdcard/Download/files.zip',
    target: path.join(process.env.HOME, 'ZEUS_WORKSPACE'),
    bin: 'unzip'
};

const init = () => {
    try {
        console.log(`[SYS] Validando origen: ${CONFIG.source}`);
        if (!fs.existsSync(CONFIG.source)) throw new Error('SOURCE_NOT_FOUND');

        if (!fs.existsSync(CONFIG.target)) {
            fs.mkdirSync(CONFIG.target, { recursive: true });
            console.log(`[SYS] Directorio Zeus creado.`);
        }

        console.log(`[EXEC] Descomprimiendo flujo binario...`);
        execSync(`${CONFIG.bin} -o ${CONFIG.source} -d ${CONFIG.target}`);

        const map = fs.readdirSync(CONFIG.target);
        console.log(`[DONE] Operación exitosa. Nodos extraídos: ${map.length}`);
        console.table(map.map(f => ({ file: f, path: CONFIG.target })));

    } catch (err) {
        console.error(`[FATAL] Fallo en la secuencia: ${err.message}`);
        process.exit(1);
    }
};

init();
