import fs from 'node:fs';
import http from 'node:http';
import path from 'node:path';
import { spawn } from 'node:child_process';

const PROXY_HOST = '127.0.0.1';
const PROXY_PORT = 8088;
const APACHE_HOST = '127.0.0.1';
const APACHE_PORT = 80;
const TARGET_VHOST = 'Sigvos_laravel.test';

const LOCAL_CLOUDFLARED = path.join(
  process.env.LOCALAPPDATA || '',
  'sigvos-tunnel',
  'cloudflared.exe',
);
const CLOUDFLARED_BIN = fs.existsSync(LOCAL_CLOUDFLARED)
  ? LOCAL_CLOUDFLARED
  : 'cloudflared';

const server = http.createServer((req, res) => {
  const headers = { ...req.headers };
  headers.host = TARGET_VHOST;
  headers.connection = 'close';

  const proxyReq = http.request(
    {
      hostname: APACHE_HOST,
      port: APACHE_PORT,
      path: req.url,
      method: req.method,
      headers,
    },
    (proxyRes) => {
      res.writeHead(proxyRes.statusCode ?? 502, proxyRes.headers);
      proxyRes.pipe(res, { end: true });
    },
  );

  proxyReq.on('error', (err) => {
    if (!res.headersSent) {
      res.writeHead(502, { 'Content-Type': 'application/json; charset=utf-8' });
    }
    res.end(
      JSON.stringify({
        message: 'Error al conectar con Apache de Laragon.',
        error: err.message,
      }),
    );
  });

  req.pipe(proxyReq, { end: true });
});

let currentChild = null;
let shuttingDown = false;
let liveUrl = null;

function stopChild(child) {
  if (!child || child.pid == null) return;
  if (process.platform === 'win32') {
    spawn('taskkill', ['/PID', String(child.pid), '/T', '/F'], {
      stdio: 'ignore',
      windowsHide: true,
    });
  } else {
    child.kill('SIGTERM');
  }
}

function handleOutput(chunk, stream) {
  const text = chunk.toString();
  stream.write(text);

  const match = text.match(/https:\/\/[a-z0-9-]+\.trycloudflare\.com/i);
  if (match && match[0] !== liveUrl) {
    liveUrl = match[0];
    console.log(`[sigvos_tunnel] LIVE URL: ${liveUrl}`);
  }
}

function startTunnel() {
  if (shuttingDown) return;
  liveUrl = null;

  const child = spawn(
    CLOUDFLARED_BIN,
    [
      'tunnel',
      '--url',
      `http://${PROXY_HOST}:${PROXY_PORT}`,
      '--no-autoupdate',
      '--protocol',
      'http2',
    ],
    {
      stdio: ['ignore', 'pipe', 'pipe'],
      windowsHide: true,
    },
  );
  currentChild = child;

  child.stdout?.on('data', (chunk) => handleOutput(chunk, process.stdout));
  child.stderr?.on('data', (chunk) => handleOutput(chunk, process.stderr));

  child.on('exit', (code, signal) => {
    if (currentChild === child) {
      currentChild = null;
    }
    if (shuttingDown) return;
    console.error(
      `[sigvos_tunnel] cloudflared exited (code=${code}, signal=${signal}). Restarting in 3s...`,
    );
    setTimeout(startTunnel, 3000);
  });

  child.on('error', (err) => {
    if (shuttingDown) return;
    console.error(
      `[sigvos_tunnel] Failed to spawn ${CLOUDFLARED_BIN}: ${err.message}. Retrying in 5s...`,
    );
    setTimeout(startTunnel, 5000);
  });
}

function shutdown() {
  if (shuttingDown) return;
  shuttingDown = true;
  stopChild(currentChild);
  server.close(() => process.exit(0));
  setTimeout(() => process.exit(0), 1500);
}

process.on('SIGINT', shutdown);
process.on('SIGTERM', shutdown);

server.listen(PROXY_PORT, PROXY_HOST, () => {
  console.log(
    `[sigvos_tunnel] Proxy listening on http://${PROXY_HOST}:${PROXY_PORT} -> http://${APACHE_HOST}:${APACHE_PORT} (Host: ${TARGET_VHOST})`,
  );
  startTunnel();
});
