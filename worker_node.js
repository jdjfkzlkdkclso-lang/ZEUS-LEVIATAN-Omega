const { parentPort, workerData } = require('worker_threads');
const { spawn } = require('child_process');

const id = workerData.id;
const engine = spawn('./engine');

engine.stdout.on('data', (data) => {
    parentPort.postMessage({ id, result: data.toString().trim() });
});

parentPort.on('message', (msg) => {
    if (msg === 'PROC') {
        engine.stdin.write('A\n');
    } else if (msg === 'TERM') {
        engine.stdin.write('EXIT\n');
        process.exit(0);
    }
});
