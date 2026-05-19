const { spawn, exec } = require('child_process');
const http = require('http');

const FREQ = 110;
let audioProc = null;

function startResonance() {
    if (audioProc) return;
    // Síntesis directa en memoria con SoX: 0 disco, 0 latencia
    audioProc = spawn('play', ['-q', '-n', 'synth', 'sine', FREQ, 'vol', '0.8', 'repeat', '9999']);
    console.log(`[ZEUS] Resonancia ${FREQ}Hz inyectada en kernel de audio. PID: ${audioProc.pid}`);
}

function stopResonance() {
    if (audioProc) {
        audioProc.kill('SIGKILL');
        audioProc = null;
        console.log(`[ZEUS] Frecuencia suprimida.`);
    }
}

const server = http.createServer((req, res) => {
    res.setHeader('Content-Type', 'application/json');
    if (req.url === '/start') {
        startResonance();
        res.end(JSON.stringify({ status: 'ACTIVE', frequency: FREQ }));
    } else if (req.url === '/stop') {
        stopResonance();
        res.end(JSON.stringify({ status: 'TERMINATED' }));
    } else if (req.url === '/shutdown') {
        stopResonance();
        # exec('termux-wake-unlock');  # DESACTIVADO POR SEGURIDAD
        res.end(JSON.stringify({ status: 'SYSTEM_HALT' }));
        process.exit(0);
    } else {
        res.end(JSON.stringify({ status: audioProc ? 'RUNNING' : 'STANDBY', api: ['/start', '/stop', '/shutdown'] }));
    }
});

server.listen(8080, '0.0.0.0', () => {
    console.log(`[HADES] API de Control Táctico online: http://0.0.0.0:8080`);
    startResonance(); // Auto-start
});
