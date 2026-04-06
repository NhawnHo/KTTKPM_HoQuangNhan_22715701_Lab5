const express = require('express');
const app = express();
const port = 3000;

app.get('/', (req, res) => {
    res.json({
        message: 'Hello from Node.js + Docker Compose!',
        timestamp: new Date().toISOString(),
        status: 'success',
    });
});

app.get('/health', (req, res) => {
    res.status(200).json({
        status: 'OK',
        uptime: process.uptime(),
    });
});

app.listen(port, () => {
    console.log(`🚀 App running at http://localhost:${port}`);
    console.log(`📊 Health check at http://localhost:${port}/health`);
});
