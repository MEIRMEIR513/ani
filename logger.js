const fs = require('fs');
const path = require('path');
const crypto = require('crypto');

const levels = { error: 0, warn: 1, info: 2, debug: 3, trace: 4 };
const level = levels[String(process.env.LOG_LEVEL || 'debug').toLowerCase()] ?? 3;
const dir = path.resolve(process.env.LOG_DIR || './logs');
const maxBytes = Math.max(1, Number(process.env.LOG_MAX_SIZE_MB || 20)) * 1024 * 1024;
const maxFiles = Math.max(1, Number(process.env.LOG_MAX_FILES || 10));
const consoleEnabled = process.env.LOG_CONSOLE !== '0';
const fileEnabled = process.env.LOG_FILE !== '0';
let stream = null, currentDay = '', currentSize = 0;
const sessionId = crypto.randomUUID();

function openFile() {
  if (!fileEnabled) return;
  const day = new Date().toISOString().slice(0, 10);
  if (stream && day === currentDay && currentSize < maxBytes) return;
  if (stream) stream.end();
  fs.mkdirSync(dir, { recursive: true });
  currentDay = day;
  const base = path.join(dir, `remote-browser-${day}`);
  let file = base + '.jsonl';
  if (fs.existsSync(file) && fs.statSync(file).size >= maxBytes) {
    let n = 1;
    while (fs.existsSync(`${base}.${n}.jsonl`)) n++;
    file = `${base}.${n}.jsonl`;
  }
  stream = fs.createWriteStream(file, { flags: 'a' });
  currentSize = fs.existsSync(file) ? fs.statSync(file).size : 0;
  stream.on('error', e => { if (consoleEnabled) console.error('[logger] file stream error', e); });
  prune();
}
function prune() {
  try {
    const files = fs.readdirSync(dir).filter(x => /^remote-browser-.*\.jsonl$/.test(x)).sort();
    for (const f of files.slice(0, Math.max(0, files.length - maxFiles))) fs.unlinkSync(path.join(dir, f));
  } catch {}
}
function safe(value, depth = 0) {
  if (depth > 5) return '[depth-limit]';
  if (value == null || typeof value === 'number' || typeof value === 'boolean') return value;
  if (typeof value === 'string') return value.length > 2000 ? value.slice(0, 2000) + '…[truncated]' : value;
  if (Array.isArray(value)) return value.slice(0, 50).map(v => safe(v, depth + 1));
  if (typeof value === 'object') {
    const out = {};
    for (const [k, v] of Object.entries(value)) {
      if (/token|password|credential|cookie|authorization|clipboard|secret|sdp/i.test(k)) out[k] = '[redacted]';
      else out[k] = safe(v, depth + 1);
    }
    return out;
  }
  return String(value);
}
function log(levelName, component, event, fields = {}) {
  if ((levels[levelName] ?? 2) > level) return;
  const record = {
    ts: new Date().toISOString(), level: levelName, component, event,
    pid: process.pid, sessionId, ...safe(fields)
  };
  const line = JSON.stringify(record);
  if (consoleEnabled) {
    const method = levelName === 'trace' ? 'debug' : levelName;
    console[method] ? console[method](line) : console.log(line);
  }
  if (fileEnabled) {
    openFile();
    if (stream && stream.writable) { stream.write(line + '\n'); currentSize += Buffer.byteLength(line) + 1; }
  }
}
function child(component, base = {}) {
  return {
    error: (event, fields) => log('error', component, event, { ...base, ...fields }),
    warn: (event, fields) => log('warn', component, event, { ...base, ...fields }),
    info: (event, fields) => log('info', component, event, { ...base, ...fields }),
    debug: (event, fields) => log('debug', component, event, { ...base, ...fields }),
    trace: (event, fields) => log('trace', component, event, { ...base, ...fields })
  };
}
module.exports = { log, child, sessionId };
