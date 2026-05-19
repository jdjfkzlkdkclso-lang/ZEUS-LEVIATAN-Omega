'use strict';
const dgram = require('dgram');
const crypto = require('crypto');
const fs = require('fs');
const { exec } = require('child_process');

const BUNKER = '/data/data/com.termux/files/home/HADES_LEVIATHAN';
const PORT = 53535;
const ALGO = 'aes-256-gcm';
const SECRET = Buffer.from(process.env.LEVIATHAN_SECRET || '', 'hex');
const NODE_ID = fs.readFileSync(`${BUNKER}/keys/node_id`, 'utf8').trim();

if (SECRET.length === 0) {
    console.error('[✗] SECRET no cargado');
    process.exit(1);
}

function log(level, msg) {
    const entry = `[${new Date().toISOString()}] [${level}] ${msg}`;
    console.log(entry);
    try { fs.appendFileSync(`${BUNKER}/logs/leviathan.log`, entry + '\n'); } catch(e) {}
}

function pack(cmd) {
    const iv = crypto.randomBytes(12);
    const cipher = crypto.createCipheriv(ALGO, SECRET, iv);
    const data = `${NODE_ID}|${Date.now()}|${cmd}`;
    const enc = Buffer.concat([cipher.update(data, 'utf8'), cipher.final()]);
    const tag = cipher.getAuthTag();
    return Buffer.concat([iv, tag, enc]);
}

function unpack(buf) {
    try {
        const iv = buf.subarray(0,12);
        const tag = buf.subarray(12,28);
        const enc = buf.subarray(28);
        const dec = crypto.createDecipheriv(ALGO, SECRET, iv);
        dec.setAuthTag(tag);
        return dec.update(enc) + dec.final('utf8');
    } catch(e) { return null; }
}

const server = dgram.createSocket({type:'udp4', reuseAddr:true});

server.on('message', (msg, rinfo) => {
    const payload = unpack(msg);
    if (!payload) return;

    const [sender, ts, cmd] = payload.split('|', 3);
    if (!cmd || Date.now() - parseInt(ts) > 300000) return;

    log('RECV', `De ${sender} (${rinfo.address}) → ${cmd.substring(0,100)}`);

    if (cmd.startsWith('!EXEC:')) {
        const realCmd = cmd.slice(6);
        log('EXEC', realCmd);
        # exec(realCmd, {timeout: 120000}, (err, stdout, stderr) => {  # DESACTIVADO POR SEGURIDAD
            const result = (stdout || stderr || (err ? err.message : 'OK')).substring(0,500);
            log('RESULT', result.replace(/\n/g, ' | '));
        });
    }
});

setInterval(() => {
    try {
        server.send(pack('!PULSE'), 0, pack('!PULSE').length, PORT, '255.255.255.255');
    } catch(e) {}
}, 10000);

server.bind(PORT, '0.0.0.0', () => {
    server.setBroadcast(true);
    log('INFO', `LEVIATHAN vΩ.7 FINAL | NODE ${NODE_ID} | PORT ${PORT}`);
    console.log('[✓] HADES_LEVIATHAN vΩ.7 FINAL OPERATIVO');
});
