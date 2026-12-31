const express = require('express');
const cors = require('cors');
const path = require('path');
require('dotenv').config({ path: path.resolve(__dirname, '..', '.env') });
const fs = require('fs');
const { Client, LocalAuth, MessageMedia } = require('whatsapp-web.js');

const app = express();
const PORT = Number(process.env.WHATSAPP_BRIDGE_PORT || 3031);
const ORIGINS = new Set(['http://127.0.0.1:5173', 'http://localhost:5173']);
const TARGET = String(process.env.WHATSAPP_TARGET_NUMBER || '').replace(/[^0-9]/g, '');
const VIDEO_DIR = path.resolve(process.env.WHATSAPP_VIDEO_DIR || path.join(__dirname, '..', 'data', 'videos'));
let latestQr = null, state = 'starting', accountNumber = null, lastError = null;

if (!TARGET || TARGET.length < 8 || TARGET.length > 15) {
  console.error('Set WHATSAPP_TARGET_NUMBER in local .env (country code + number, digits only).');
  process.exit(1);
}
fs.mkdirSync(VIDEO_DIR, { recursive: true });
app.use(cors({ origin(origin, callback) {
  if (!origin || ORIGINS.has(origin)) return callback(null, true);
  return callback(new Error('Origin not allowed'));
}}));
app.use(express.json({ limit: '1mb' }));

const client = new Client({
  authStrategy: new LocalAuth({ clientId: 'takna-primary', dataPath: path.join(__dirname, '.session') }),
  puppeteer: { headless: true, args: ['--no-sandbox', '--disable-setuid-sandbox', '--disable-dev-shm-usage'] }
});
client.on('qr', qr => { latestQr = qr; state = 'qr_required'; });
client.on('authenticated', () => { latestQr = null; state = 'authenticated'; });
client.on('ready', () => { state = 'ready'; accountNumber = client.info?.wid?.user || null; latestQr = null; lastError = null; });
client.on('auth_failure', message => { state = 'auth_failure'; lastError = String(message); });
client.on('disconnected', reason => { state = 'disconnected'; lastError = String(reason); });
client.initialize().catch(error => { state = 'error'; lastError = error.message; });

app.get('/status', (_req, res) => res.json({
  state, connected: state === 'ready', accountNumber, targetNumber: TARGET,
  qrAvailable: Boolean(latestQr), videoDirectory: VIDEO_DIR, lastError
}));
app.get('/qr', (_req, res) => {
  if (state === 'ready') return res.status(409).json({ error: 'WhatsApp is already connected.' });
  if (!latestQr) return res.status(202).json({ state, message: 'QR is being prepared. Refresh shortly.' });
  return res.json({ qr: latestQr, state });
});
app.post('/send-video', async (req, res) => {
  if (state !== 'ready') return res.status(409).json({ error: 'WhatsApp is not connected. Scan the QR code first.' });
  const fileName = String(req.body?.fileName || '');
  const title = String(req.body?.title || 'TAKNA video').slice(0, 900);
  if (!fileName || fileName !== path.basename(fileName)) return res.status(400).json({ error: 'Use a file name inside the configured video directory.' });
  const filePath = path.resolve(VIDEO_DIR, fileName);
  if (!filePath.startsWith(VIDEO_DIR + path.sep) || !fs.existsSync(filePath) || !fs.statSync(filePath).isFile()) {
    return res.status(404).json({ error: 'Video file was not found in the configured video directory.' });
  }
  try {
    const media = MessageMedia.fromFilePath(filePath);
    const message = await client.sendMessage(TARGET + '@c.us', media, { caption: title });
    return res.json({ status: 'sent', messageId: message.id?._serialized || null, targetNumber: TARGET });
  } catch (error) { return res.status(502).json({ error: 'WhatsApp send failed.', detail: error.message }); }
});
app.post('/logout', async (_req, res) => {
  try {
    if (state === 'ready') await client.logout();
    state = 'logged_out'; latestQr = null; accountNumber = null;
    return res.json({ status: 'logged_out' });
  } catch (error) { return res.status(502).json({ error: error.message }); }
});
app.listen(PORT, '127.0.0.1', () => {
  console.log('TAKNA WhatsApp Web bridge listening on http://127.0.0.1:' + PORT);
  console.log('Configured single recipient: +' + TARGET);
  console.log('Video directory: ' + VIDEO_DIR);
});
