// Serves the web build (app/build/web) on a free local port, for the
// headless Chromium checks (web_check.mjs, web_walk.mjs). Unknown paths fall
// back to index.html, as a single-page app host does.
import { createServer } from 'node:http';
import { readFile, stat } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

export const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
export const webRoot = path.join(root, 'app/build/web');

const TYPES = {
  '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.json': 'application/json',
  '.wasm': 'application/wasm', '.png': 'image/png', '.webp': 'image/webp', '.ttf': 'font/ttf',
  '.otf': 'font/otf', '.css': 'text/css', '.ico': 'image/x-icon', '.svg': 'image/svg+xml',
  '.frag': 'application/octet-stream', '.bin': 'application/octet-stream',
};

// Starts the server; resolves to it once it listens.
export async function serve() {
  await stat(path.join(webRoot, 'index.html')).catch(() => {
    throw new Error('No web build in app/build/web; run `flutter build web --release --no-web-resources-cdn`');
  });
  const server = createServer(async (req, res) => {
    const url = decodeURIComponent(new URL(req.url, 'http://x').pathname);
    let file = path.join(webRoot, url);
    if (!file.startsWith(webRoot)) { res.writeHead(403).end(); return; }
    try {
      if ((await stat(file)).isDirectory()) file = path.join(file, 'index.html');
    } catch {
      file = path.join(webRoot, 'index.html');
    }
    try {
      const body = await readFile(file);
      res.writeHead(200, { 'content-type': TYPES[path.extname(file)] ?? 'application/octet-stream' });
      res.end(body);
    } catch {
      res.writeHead(404).end();
    }
  });
  return new Promise((resolve) => server.listen(0, '127.0.0.1', () => resolve(server)));
}

// The server's base URL.
export const baseUrl = (server) => `http://127.0.0.1:${server.address().port}`;
