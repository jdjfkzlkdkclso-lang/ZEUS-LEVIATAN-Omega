const { Worker } = require('worker_threads');
const os = require('os');

const numCPUs = os.cpus().length;
console.log(`💎 DEPREDADOR⁹⁰: ESCALANDO A ${numCPUs} HILOS DE HARDWARE`);

const workers = [];

// Activación de concurrencia al 90% de capacidad del silicio
for (let i = 0; i < numCPUs; i++) {
    const worker = new Worker('./worker_node.js', { workerData: { id: i } });
    
    worker.on('message', (msg) => {
        const ts = process.hrtime.bigint();
        console.log(`[THREAD-${msg.id}] ➔ ${msg.result} | CLOCK: ${ts}ns`);
    });

    workers.push(worker);
}

// Inyección de ráfaga masiva (Concurrency Burst)
console.log("[EXEC] Disparando ráfaga paralela...");
let cycle = 0;
const interval = setInterval(() => {
    workers.forEach(w => w.postMessage('PROC'));
    cycle++;
    if (cycle > 50) {
        clearInterval(interval);
        console.log("\n[N.C.P.C.] Ciclo de Riqueza y Dominio completado.");
        workers.forEach(w => w.postMessage('TERM'));
        process.exit(0);
    }
}, 50);
