import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { mkdirSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { setTimeout } from 'node:timers/promises';

const [vmService, device, ...selection] = process.argv.slice(2);
if (!vmService || !device) {
  throw new Error('Usage: node tool/capture.mjs VM_SERVICE_URL DEVICE_ID [screen ...]');
}
const adbPath = process.env.ADB ?? 'adb';
const adb = (...args) => execFileSync(adbPath, ['-s', device, ...args], {
  maxBuffer: 12 * 1024 * 1024,
});
const output = join('docs', 'screenshots');
const socketUrl = new URL(vmService);
socketUrl.protocol = socketUrl.protocol === 'https:' ? 'wss:' : 'ws:';
if (!socketUrl.pathname.endsWith('/ws')) {
  socketUrl.pathname = socketUrl.pathname.replace(/\/?$/, '/ws');
}
const socket = new WebSocket(socketUrl);
const requests = new Map();
let id = 0;
socket.addEventListener('message', event => {
  const message = JSON.parse(event.data);
  const request = requests.get(message.id);
  if (!request) return;
  requests.delete(message.id);
  clearTimeout(request.timer);
  if (message.error) request.reject(new Error(JSON.stringify(message.error)));
  else request.resolve(message.result);
});
await new Promise((resolve, reject) => {
  socket.addEventListener('open', resolve, { once: true });
  socket.addEventListener('error', reject, { once: true });
});
function rpc(method, params = {}) {
  return new Promise((resolve, reject) => {
    const requestId = ++id;
    const timer = globalThis.setTimeout(() => {
      requests.delete(requestId);
      reject(new Error('Timed out waiting for ' + method));
    }, 12000);
    requests.set(requestId, { resolve, reject, timer });
    socket.send(JSON.stringify({ jsonrpc: '2.0', id: requestId, method, params }));
  });
}

const originalSize = adb('shell', 'wm', 'size').toString().match(/Override size:\s*(\d+x\d+)/)?.[1] ?? 'reset';
const originalDensity = adb('shell', 'wm', 'density').toString().match(/Override density:\s*(\d+)/)?.[1] ?? 'reset';
try {
  const vm = await rpc('getVM');
  const isolateId = vm.isolates[0].id;
  const { screens } = await rpc('ext.dating.screens', { isolateId });
  const chosen = screens.filter(screen => !selection.length || selection.includes(screen.name));
  if (!chosen.length) throw new Error('No matching screens');
  adb('shell', 'wm', 'density', '320');
  let previousDigest;

  for (const height of new Set(chosen.map(screen => screen.height))) {
    adb('shell', 'wm', 'size', '720x' + height * 2);
    await setTimeout(900);
    for (const theme of ['light', 'dark']) {
      const directory = join(output, theme);
      mkdirSync(directory, { recursive: true });
      for (const screen of chosen.filter(screen => screen.height === height)) {
        await rpc('ext.dating.capture', { isolateId, screen: screen.name, theme });
        const file = join(directory, screen.name + '.png');
        let snapshot;
        for (let attempt = 0; attempt < 5; attempt++) {
          await setTimeout(200);
          snapshot = adb('exec-out', 'screencap', '-p');
          const digest = createHash('sha256').update(snapshot).digest('hex');
          if (digest !== previousDigest || attempt === 4) {
            previousDigest = digest;
            break;
          }
        }
        writeFileSync(file, snapshot);
        execFileSync('python', ['-c', [
          'import sys',
          'from PIL import Image',
          'path, height = sys.argv[1], int(sys.argv[2])',
          'with Image.open(path) as image:',
          '    if image.size != (720, height * 2):',
          '        raise ValueError(f"Unexpected emulator framebuffer: {image.size}")',
          '    frame = image.convert("RGB").resize((360, height), Image.Resampling.LANCZOS)',
          'frame.save(path, optimize=True)',
        ].join('\n'), file, String(height)]);
        console.log(theme, screen.name);
      }
    }
  }
} finally {
  adb('shell', 'wm', 'size', originalSize);
  adb('shell', 'wm', 'density', originalDensity);
  socket.close();
}
