const express = require('express');
const { createProxyMiddleware } = require('http-proxy-middleware');
const cors = require('cors');

const app = express();
const PORT = 3001;

app.use(cors());

// Ruta de debug para ver qué está disponible
app.get('/debug', async (req, res) => {
  try {
    const response = await fetch('https://adamix.net/medioambiente/');
    const data = await response.text();
    res.send(`<pre>${data}</pre>`);
  } catch (error) {
    res.send(`Error: ${error.message}`);
  }
});

app.use('/api', createProxyMiddleware({
  target: 'https://adamix.net/medioambiente',
  changeOrigin: true,
  pathRewrite: {
    '^/api': '', // Sin medioambiente aquí
  },
  onProxyReq: (proxyReq, req, res) => {
    console.log(`URL original: ${req.url}`);
    console.log(`URL destino: https://adamix.net/medioambiente${req.url.replace('/api', '')}`);
  }
}));

app.listen(PORT, () => {
  console.log(`Proxy corriendo en http://localhost:${PORT}`);
  console.log(`Debug en http://localhost:${PORT}/debug`);
});