const express = require('express');
const app = express();
app.use(express.json());

const LICENSE = "TAIGER-LEVIATAN-OMEGA-777";

app.post('/analyze', (req, res) => {
    if (req.headers['x-api-key'] !== LICENSE) return res.status(403).json({status:"DENIED"});
    res.json({
        status: "ELITE_SUCCESS",
        verdict: "HIGH_YIELD",
        metrics: { cpu: process.cpuUsage(), mem: process.memoryUsage().rss },
        timestamp: new Date().toISOString()
    });
});

app.listen(9090, '0.0.0.0', () => console.log("API 9090 UP"));
