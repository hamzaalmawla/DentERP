// Measures the first and the next opening of the web app, until the login shows (mobile/README.md, "Web").
//
//   node tool/web_speed.mjs [--runs 3] [--nexts 1] [--release folder] [--chromium] [--shot folder] [build folder]
//
// --release: a newer build, served from then on, for the first opening after a new release.
// Needs Node 22, Google Chrome and openssl; no package. It serves the build like
// deploy/nginx/templates/default.conf.template does (HTTP/2, no-cache with 304, the Brotli files of
// backend/pack_web_app.sh when it was run on the build, gzip level 6 for the rest) and opens it in
// Chrome at the size of an iPhone 13, on 4 Mbit/s with 150 ms delay. Chrome takes the engine file that Safari takes; --chromium leaves it its own.
// Chrome on a computer is faster than an iPhone, so compare the numbers with each other only.
import { spawn, execFileSync } from 'node:child_process';
import { createSecureServer } from 'node:http2';
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, statSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { extname, join, resolve } from 'node:path';
import { createHash, X509Certificate } from 'node:crypto';
import { constants, gzipSync } from 'node:zlib';

const args = process.argv.slice(2);
const option = (name, fallback) => {
  const at = args.indexOf(name);
  return at < 0 ? fallback : args.splice(at, 2)[1];
};
const flag = (name) => {
  const at = args.indexOf(name);
  return at >= 0 && args.splice(at, 1).length > 0;
};
const runs = Number(option('--runs', 3));
const nexts = Number(option('--nexts', 1)); // how often each run opens the app again
const release = option('--release', null);
const shots = option('--shot', null);
const chromium = flag('--chromium');
const build = resolve(args[0] ?? 'build/web');
for (const folder of [build, release].filter(Boolean)) {
  if (!existsSync(join(folder, 'index.html'))) throw new Error(`No web build in ${folder}`);
}
let root = build;

const line = { offline: false, latency: 150, downloadThroughput: 500_000, uploadThroughput: 500_000 };
const chromePath =
  process.env.CHROME_PATH ??
  ['C:/Program Files/Google/Chrome/Application/chrome.exe', '/usr/bin/google-chrome'].find(existsSync);

// The policy and the caching of the real server, read from its template, so the two cannot differ.
const template = readFileSync(new URL('../../deploy/nginx/templates/default.conf.template', import.meta.url), 'utf8');
const policy = template.match(/default "(default-src 'none'; script-src[^"]*)"/)[1];

const temp = mkdtempSync(join(tmpdir(), 'web-speed-'));
const types = {
  '.html': 'text/html', '.js': 'application/javascript', '.json': 'application/json', '.css': 'text/css',
  '.wasm': 'application/wasm', '.png': 'image/png', '.ttf': 'font/ttf', '.otf': 'font/otf',
};
// What nginx compresses itself (gzip_types; text/html always).
const gzipped = new Set(['.html', '.js', '.json', '.css', '.wasm', '.ttf', '.bin', '.frag']);
const kept = new Map();

function serve(request, response) {
  const path = new URL(request.url, 'https://localhost').pathname;
  if (!path.startsWith('/app/')) return void response.writeHead(404).end();
  const name = path === '/app/' ? 'index.html' : decodeURIComponent(path.slice(5));
  const file = resolve(root, name);
  if (!file.startsWith(root) || !existsSync(file) || !statSync(file).isFile()) {
    return void response.writeHead(404).end();
  }
  const extension = extname(file);
  const accepts = request.headers['accept-encoding'] ?? '';
  const brotli = accepts.includes('br') && existsSync(join(root, '.br', name));
  const gzip = !brotli && accepts.includes('gzip') && gzipped.has(extension);
  const sent = brotli ? join(root, '.br', name) : file;
  const { mtimeMs, size } = statSync(sent);
  const headers = {
    'content-type': types[extension] ?? 'application/octet-stream',
    'cache-control': 'no-cache',
    'content-security-policy': policy,
    'x-content-type-options': 'nosniff',
    'last-modified': new Date(mtimeMs).toUTCString(),
    etag: `${gzip ? 'W/' : ''}"${Math.floor(mtimeMs / 1000).toString(16)}-${size.toString(16)}"`,
  };
  if (request.headers['if-none-match'] === headers.etag) return void response.writeHead(304, headers).end();
  if (!kept.has(sent) || kept.get(sent).etag !== headers.etag) {
    const bytes = readFileSync(sent);
    kept.set(sent, {
      etag: headers.etag,
      bytes: gzip ? gzipSync(bytes, { level: 6, strategy: constants.Z_DEFAULT_STRATEGY }) : bytes,
    });
  }
  if (brotli || gzip) headers['content-encoding'] = brotli ? 'br' : 'gzip';
  const { bytes } = kept.get(sent);
  response.writeHead(200, { ...headers, 'content-length': bytes.length }).end(bytes);
}

/// One connection to Chrome's debugging port.
class Chrome {
  static async start(profile) {
    const chrome = new Chrome();
    const portFile = join(profile, 'DevToolsActivePort');
    rmSync(portFile, { force: true }); // from the run before
    chrome.process = spawn(chromePath, [
      '--headless=new', '--remote-debugging-port=0', `--user-data-dir=${profile}`, '--no-first-run',
      '--no-default-browser-check', '--disable-extensions', '--disable-background-networking', '--hide-scrollbars',
      `--ignore-certificate-errors-spki-list=${pin}`, 'about:blank',
    ], { stdio: 'ignore' });
    for (let i = 0; !existsSync(portFile) || !readFileSync(portFile, 'utf8').includes('\n'); i++) {
      if (i > 300) throw new Error('Chrome did not start');
      await sleep(100);
    }
    const [port, path] = readFileSync(portFile, 'utf8').split('\n');
    chrome.socket = new WebSocket(`ws://127.0.0.1:${port}${path}`);
    chrome.waiting = new Map();
    chrome.heard = () => {};
    chrome.socket.onmessage = ({ data }) => {
      const message = JSON.parse(data);
      if (!message.id) return chrome.heard(message);
      const { done, failed } = chrome.waiting.get(message.id);
      chrome.waiting.delete(message.id);
      message.error ? failed(new Error(message.error.message)) : done(message.result);
    };
    await new Promise((done, failed) => Object.assign(chrome.socket, { onopen: done, onerror: failed }));
    return chrome;
  }

  send(method, params = {}, sessionId) {
    const id = (this.last = (this.last ?? 0) + 1);
    this.socket.send(JSON.stringify({ id, method, params, sessionId }));
    return new Promise((done, failed) => this.waiting.set(id, { done, failed }));
  }

  async stop() {
    const ended = new Promise((done) => this.process.once('exit', done));
    await this.send('Browser.close').catch(() => {});
    await ended;
  }
}

const sleep = (ms) => new Promise((done) => setTimeout(done, ms));

/// Opens the app in a new tab and waits until nothing more is loaded after the login.
async function open(chrome, label) {
  const { targetId } = await chrome.send('Target.createTarget', { url: 'about:blank' });
  const { sessionId } = await chrome.send('Target.attachToTarget', { targetId, flatten: true });
  const files = new Map();
  const errors = [];
  let lastNews = Date.now();
  chrome.heard = ({ method, params, sessionId: from }) => {
    const key = `${from} ${params?.requestId}`;
    if (method === 'Target.attachedToTarget') {
      // The database worker: the same connection for what it loads.
      const worker = params.sessionId;
      chrome.send('Network.enable', {}, worker).catch(() => {});
      chrome.send('Network.emulateNetworkConditions', line, worker).catch(() => {});
      chrome.send('Runtime.runIfWaitingForDebugger', {}, worker).catch(() => {});
    } else if (method === 'Network.requestWillBeSent') {
      files.set(key, { url: params.request.url, asked: params.timestamp });
      lastNews = Date.now();
    } else if (method === 'Network.responseReceived' && files.has(key)) {
      Object.assign(files.get(key), {
        status: params.response.status,
        encoding: params.response.headers['content-encoding'] ?? '',
        cached: params.response.fromDiskCache,
      });
    } else if (method === 'Network.loadingFinished' && files.has(key)) {
      Object.assign(files.get(key), { bytes: params.encodedDataLength, done: params.timestamp });
      lastNews = Date.now();
    } else if (method === 'Runtime.exceptionThrown') {
      errors.push(params.exceptionDetails.exception?.description ?? params.exceptionDetails.text);
    } else if (method === 'Log.entryAdded' && params.entry.level === 'error') {
      errors.push(`${params.entry.text} ${params.entry.url ?? ''}`);
    }
  };
  const page = (method, params) => chrome.send(method, params, sessionId);
  // Also the shared worker of the database, which belongs to no page.
  await chrome.send('Target.setAutoAttach', {
    autoAttach: true, waitForDebuggerOnStart: true, flatten: true,
    filter: [{ type: 'shared_worker' }],
  });
  await page('Network.enable');
  await page('Runtime.enable');
  await page('Log.enable');
  await page('Page.enable');
  await page('Target.setAutoAttach', { autoAttach: true, waitForDebuggerOnStart: true, flatten: true });
  await page('Network.emulateNetworkConditions', line);
  await page('Emulation.setDeviceMetricsOverride', { width: 390, height: 844, deviceScaleFactor: 3, mobile: true });
  await page('Page.addScriptToEvaluateOnNewDocument', {
    source: `
      ${chromium ? '' : 'delete Intl.v8BreakIterator;'}
      window.speed = {};
      new PerformanceObserver((list) => {
        for (const entry of list.getEntries()) speed[entry.name] = Math.round(entry.startTime);
      }).observe({ type: 'paint', buffered: true });
      addEventListener('flutter-first-frame', () => { speed.firstFrame = Math.round(performance.now()); });
      (function look() {
        // The app is at the login, and that frame has been drawn.
        if (speed.firstFrame && location.hash === '#/login') {
          return requestAnimationFrame(() => requestAnimationFrame(() => {
            speed.login = Math.round(performance.now());
          }));
        }
        requestAnimationFrame(look);
      })();`,
  });
  await page('Page.navigate', { url: `https://localhost:${port}/app/` });
  let speed = {};
  for (const start = Date.now(); Date.now() - start < 60_000; await sleep(200)) {
    speed = (await page('Runtime.evaluate', { expression: 'window.speed', returnByValue: true })).result.value ?? {};
    const open = [...files.values()].some((file) => !file.done && file.status !== undefined);
    if (speed.login && !open && Date.now() - lastNews > 1500) break;
  }
  if (!speed.login) errors.push('The login did not show within 60 s');
  if (shots) {
    mkdirSync(shots, { recursive: true });
    const { data } = await page('Page.captureScreenshot');
    writeFileSync(join(shots, `${label}.png`), Buffer.from(data, 'base64'));
  }
  chrome.heard = () => {};
  await chrome.send('Target.closeTarget', { targetId });
  const list = [...files.values()].filter((file) => file.url.startsWith('http'));
  const first = Math.min(...list.map((file) => file.asked));
  return {
    speed,
    errors,
    bytes: list.reduce((sum, file) => sum + (file.bytes ?? 0), 0),
    end: Math.round((Math.max(...list.map((file) => file.done ?? 0)) - first) * 1000),
    foreign: list.filter((file) => new URL(file.url).host !== `localhost:${port}`).map((file) => file.url),
    files: list.map((file) => ({
      name: file.url.replace(/^https:\/\/[^/]+/, ''),
      status: file.status,
      encoding: file.encoding,
      bytes: file.bytes ?? 0,
      from: Math.round((file.asked - first) * 1000),
      to: Math.round((file.done - first) * 1000),
    })),
  };
}

execFileSync('openssl', [
  'req', '-x509', '-newkey', 'rsa:2048', '-nodes', '-days', '2', '-subj', '//CN=localhost',
  '-addext', 'subjectAltName=DNS:localhost', '-keyout', join(temp, 'key.pem'), '-out', join(temp, 'cert.pem'),
], { stdio: 'ignore' });
const cert = readFileSync(join(temp, 'cert.pem'));
const publicKey = new X509Certificate(cert).publicKey.export({ type: 'spki', format: 'der' });
const pin = createHash('sha256').update(publicKey).digest('base64');
const server = createSecureServer({ key: readFileSync(join(temp, 'key.pem')), cert, allowHTTP1: true }, serve);
await new Promise((done) => server.listen(0, '127.0.0.1', done));
const { port } = server.address();

const middle = (values) => [...values].sort((a, b) => a - b)[Math.floor(values.length / 2)];
const results = { first: [], next: [], ...(release && { release: [] }) };
try {
  for (let run = 1; run <= runs; run++) {
    const profile = join(temp, `profile-${run}`);
    mkdirSync(profile);
    for (const kind of ['first', ...Array(nexts).fill('next'), ...(release ? ['release'] : [])]) {
      root = kind === 'release' ? resolve(release) : build;
      // A new process: only what is on the disk is still there, as after closing the app.
      const chrome = await Chrome.start(profile);
      try {
        results[kind].push(await open(chrome, `${kind}-${run}`));
      } finally {
        await chrome.stop();
      }
    }
  }
} finally {
  server.close();
  // Chrome's helpers may still write to the profile for a moment. What stays is a temporary folder.
  for (let i = 0; i < 20 && existsSync(temp); i++) {
    try {
      rmSync(temp, { recursive: true, force: true });
    } catch {
      await sleep(250);
    }
  }
}

const seconds = (ms) => (ms === undefined ? '-' : `${(ms / 1000).toFixed(1)} s`);
console.log(`${build}, ${chromium ? "Chrome's" : "Safari's"} engine file, 4 Mbit/s, 150 ms, middle of ${runs} runs`);
for (const [kind, list] of Object.entries(results)) {
  const of = (pick) => middle(list.map(pick));
  console.log(
    `${kind} opening: login after ${seconds(of((r) => r.speed.login))} ` +
      `(each: ${list.map((r) => seconds(r.speed.login)).join(', ')}), loading message ` +
      `${seconds(of((r) => r.speed['first-contentful-paint']))}, all loaded ${seconds(of((r) => r.end))}, ` +
      `${(of((r) => r.bytes) / 1e6).toFixed(2)} MB`,
  );
}
for (const [kind, list] of Object.entries(results)) {
  console.log(`\n${kind} opening, last run: name, status, encoding, bytes, asked and done (ms)`);
  for (const file of list.at(-1).files) {
    console.log(`  ${file.name} ${file.status} ${file.encoding || '-'} ${file.bytes} ${file.from} ${file.to}`);
  }
  console.log(`  ${JSON.stringify(list.at(-1).speed)}`);
}
const all = Object.values(results).flat();
// A preload that does not fit the later request makes the browser load the file twice.
const twice = (r) =>
  r.files.filter((file, i) => file.bytes > 1000 && r.files.findIndex((other) => other.name === file.name) < i);
const problems = [
  ...new Set(
    all.flatMap((r) => [
      ...r.errors,
      ...r.foreign.map((url) => `Other server: ${url}`),
      ...twice(r).map((file) => `Loaded twice: ${file.name}`),
      ...r.files.filter((file) => file.status >= 400).map((file) => `${file.status}: ${file.name}`),
    ]),
  ),
];
if (problems.length > 0) {
  console.error(`\nPROBLEMS\n${problems.join('\n')}`);
  process.exitCode = 1;
}
