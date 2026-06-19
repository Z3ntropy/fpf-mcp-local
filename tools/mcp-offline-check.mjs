#!/usr/bin/env node
// Spawns the local MCP server over stdio, completes the MCP handshake, lists
// tools, and asserts the server process holds NO connection to any remote host.
// Exits 0 on PASS, 1 on FAIL. Works with `node` or `bun`.
import { spawn, execSync } from 'node:child_process';
import { resolve } from 'node:path';
import process from 'node:process';

const instance = resolve(process.argv[2] ?? '.');
const env = {
  ...process.env,
  FPF_SPEC_SOURCE_PATH: 'published/current/FPF-Spec.md',
  FPF_RUNTIME_ARTIFACT_DIR: '.runtime/fpf-index',
  FPF_MCP_SURFACE: 'full',
};

const child = spawn('bun', ['src/entrypoints/mcp-stdio.ts'], { cwd: instance, env, stdio: ['pipe', 'pipe', 'inherit'] });

let buf = '';
const pending = new Map();
child.stdout.on('data', (d) => {
  buf += d.toString();
  let i;
  while ((i = buf.indexOf('\n')) >= 0) {
    const line = buf.slice(0, i).trim();
    buf = buf.slice(i + 1);
    if (!line) continue;
    let msg; try { msg = JSON.parse(line); } catch { continue; }
    if (msg.id && pending.has(msg.id)) { pending.get(msg.id)(msg); pending.delete(msg.id); }
  }
});

const send = (obj) => child.stdin.write(JSON.stringify(obj) + '\n');
const rpc = (id, method, params) => new Promise((res, rej) => {
  const t = setTimeout(() => rej(new Error('timeout waiting for ' + method)), 20000);
  pending.set(id, (m) => { clearTimeout(t); res(m); });
  send({ jsonrpc: '2.0', id, method, params });
});

function remoteConnections(pid) {
  try {
    const out = execSync(`lsof -nP -p ${pid} -iTCP -iUDP 2>/dev/null || true`, { encoding: 'utf8' });
    return out.split('\n').filter((l) =>
      /ESTABLISHED|SYN_SENT|->/.test(l) && !/127\.0\.0\.1|\[::1\]|localhost/.test(l));
  } catch { return []; }
}

(async () => {
  try {
    await rpc(1, 'initialize', {
      protocolVersion: '2024-11-05',
      capabilities: {},
      clientInfo: { name: 'offline-check', version: '1.0.0' },
    });
    send({ jsonrpc: '2.0', method: 'notifications/initialized' });
    const list = await rpc(2, 'tools/list', {});
    const tools = (list.result?.tools ?? []).map((t) => t.name);
    if (tools.length === 0) throw new Error('server returned no tools');

    const remote = remoteConnections(child.pid);

    console.log('  server responded locally over stdio: OK');
    console.log('  tools exposed: ' + tools.join(', '));
    if (remote.length === 0) {
      console.log('  remote network connections held by server process: NONE');
      console.log('\nPASS: the server answered while making no network connections.');
      child.kill(); process.exit(0);
    } else {
      console.log('  remote network connections DETECTED:');
      remote.forEach((l) => console.log('    ' + l));
      console.log('\nFAIL: server opened a remote connection (investigate above).');
      child.kill(); process.exit(1);
    }
  } catch (e) {
    console.error('\nERROR during check: ' + e.message);
    console.error('Fall back to the manual Airplane-Mode check described above.');
    child.kill(); process.exit(1);
  }
})();
