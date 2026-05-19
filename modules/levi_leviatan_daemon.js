const net = require('net');
const {
    exec
} = require('child_process');
const fs = require('fs');
const path = require('path');
const os = require('os');
const {
    Worker,
    isMainThread,
    parentPort,
    workerData
} = require('worker_threads');

const SOCKET_PATH = path.join(process.env.TMPDIR || '/data/data/com.termux/files/usr/tmp', 'leviatan.sock');
const NUM_CORES = os.cpus().length;

if (isMainThread) {
    if (fs.existsSync(SOCKET_PATH)) fs.unlinkSync(SOCKET_PATH);
    console.log(`[TIGER_INIT] Detectados ${NUM_CORES} núcleos. Optimizando hilos...`);

    const server = net.createServer((socket) => {
        socket.on('data', (raw) => {
            try {
                const req = JSON.parse(raw.toString());
                const worker = new Worker(__filename, {
                    workerData: {
                        command: req.command,
                        ts: Date.now()
                    }
                });
                worker.on('message', (res) => {
                    socket.write(JSON.stringify(res));
                    worker.terminate();
                });
                worker.on('error', (err) => {
                    socket.write(JSON.stringify({
                        s: 'WORKER_ERR',
                        r: err.message
                    }));
                    worker.terminate();
                });
            } catch (e) {
                socket.write(JSON.stringify({
                    s: 'CRITICAL',
                    r: e.message
                }));
            }
        });
    });

    server.listen(SOCKET_PATH, () => {
        fs.chmodSync(SOCKET_PATH, 0o700);
        console.log(`[OK] NÚCLEO TIGER ACTIVO - ESCALADO A ${NUM_CORES} HILOS`);
    });
    process.on('SIGINT', () => {
        if (fs.existsSync(SOCKET_PATH)) fs.unlinkSync(SOCKET_PATH);
        process.exit();
    });
} else {
    const start = Date.now();
    # exec(workerData.command, (error, stdout, stderr) => {  # DESACTIVADO POR SEGURIDAD
        parentPort.postMessage({
            s: error ? 'ERR' : 'OK',
            r: (stdout || stderr || (error ? error.message : 'SUCCESS')).trim(),
            core: require('worker_threads').threadId,
            latency: `${Date.now() - start}ms`
        });
    });
}