'use strict';

const express = require('express');
const { authenticator } = require('otplib');
const QRCode = require('qrcode');

// ---------------------------------------------------------------------------
// One fixed account for testing — secret regenerates each server restart, so
// re-scan the QR code if you restart the server.
// ---------------------------------------------------------------------------
const SECRET = authenticator.generateSecret();
const ISSUER = 'MF TestApp';
const USERNAME = 'admin';
const PASSWORD = 'password123';
const ACCOUNT_LABEL = `${USERNAME}@testapp.local`;
const otpauthUrl = authenticator.keyuri(ACCOUNT_LABEL, ISSUER, SECRET);

const app = express();
app.use(express.urlencoded({ extended: true }));
app.use(express.json());

// ---------------------------------------------------------------------------
// Helper — HTML shell
// ---------------------------------------------------------------------------
function page(title, body) {
  return `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>${title} — MF TestApp</title>
  <style>
    *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
    body {
      font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
      background: #f2f4f7;
      color: #0f172a;
      min-height: 100vh;
      display: flex;
      align-items: center;
      justify-content: center;
      padding: 24px;
    }
    .card {
      background: #fff;
      border-radius: 20px;
      padding: 40px;
      width: 100%;
      max-width: 480px;
      box-shadow: 0 4px 24px rgba(0,0,0,.08);
    }
    h1 { font-size: 22px; font-weight: 700; margin-bottom: 6px; }
    h2 { font-size: 17px; font-weight: 600; margin: 24px 0 8px; }
    p, label { font-size: 14px; color: #64748b; line-height: 1.6; }
    label { display: block; margin-bottom: 6px; font-weight: 500; color: #0f172a; }
    input[type=text], input[type=password] {
      width: 100%; padding: 12px 14px;
      border: 1.5px solid #e2e8f0; border-radius: 10px;
      font-size: 16px; outline: none; transition: border .15s;
    }
    input:focus { border-color: #2563eb; }
    .btn {
      display: block; width: 100%; padding: 14px;
      background: #2563eb; color: #fff;
      border: none; border-radius: 12px;
      font-size: 16px; font-weight: 600; cursor: pointer;
      margin-top: 18px; transition: background .15s;
    }
    .btn:hover { background: #1d4ed8; }
    .btn-outline {
      background: transparent; color: #2563eb;
      border: 1.5px solid #2563eb;
    }
    .btn-outline:hover { background: #eff6ff; }
    .btn-danger { background: #dc2626; }
    .btn-danger:hover { background: #b91c1c; }
    .mono {
      font-family: 'Courier New', monospace;
      background: #f8fafc; border: 1px solid #e2e8f0;
      border-radius: 8px; padding: 10px 14px;
      font-size: 15px; letter-spacing: 2px;
      word-break: break-all;
    }
    .badge {
      display: inline-block; padding: 4px 10px;
      border-radius: 20px; font-size: 12px; font-weight: 600;
    }
    .badge-success { background: #d1fae5; color: #065f46; }
    .badge-error   { background: #fee2e2; color: #991b1b; }
    .badge-info    { background: #dbeafe; color: #1e40af; }
    .divider { border: none; border-top: 1px solid #e2e8f0; margin: 24px 0; }
    .row { display: flex; gap: 12px; align-items: center; }
    .qr-wrap { text-align: center; margin: 16px 0; }
    .qr-wrap img { border-radius: 12px; border: 1px solid #e2e8f0; }
    .field { margin-bottom: 16px; }
    .hint { font-size: 12px; color: #94a3b8; margin-top: 5px; }
    .alert {
      padding: 12px 16px; border-radius: 10px;
      font-size: 14px; font-weight: 500; margin-bottom: 18px;
    }
    .alert-success { background: #d1fae5; color: #065f46; }
    .alert-error   { background: #fee2e2; color: #991b1b; }
    #timer-bar {
      height: 4px; border-radius: 2px;
      background: #2563eb; transition: width 1s linear;
      margin-top: 8px;
    }
    #countdown { font-size: 12px; color: #64748b; margin-top: 4px; }
  </style>
</head>
<body>
  <div class="card">${body}</div>
  <script>
    // Live countdown bar on any page that has #timer-bar
    (function () {
      const bar = document.getElementById('timer-bar');
      const label = document.getElementById('countdown');
      if (!bar) return;
      function tick() {
        const secs = 30 - (Math.floor(Date.now() / 1000) % 30);
        const pct = (secs / 30) * 100;
        bar.style.width = pct + '%';
        bar.style.background = secs <= 5 ? '#ef4444' : '#2563eb';
        if (label) label.textContent = 'Code refreshes in ' + secs + 's';
      }
      tick();
      setInterval(tick, 1000);
    })();
  </script>
</body>
</html>`;
}

// ---------------------------------------------------------------------------
// GET / — Login page
// ---------------------------------------------------------------------------
app.get('/', (req, res) => {
  const alert = req.query.error
    ? `<div class="alert alert-error">${req.query.error}</div>`
    : '';

  res.send(page('Login', `
    <h1>🔐 MF TestApp</h1>
    <p>A simple account to test your authenticator app against.</p>
    <hr class="divider" />
    ${alert}
    <form method="POST" action="/login">
      <div class="field">
        <label>Username</label>
        <input type="text" name="username" value="admin" autocomplete="username" />
      </div>
      <div class="field">
        <label>Password</label>
        <input type="password" name="password" value="password123"
               autocomplete="current-password" />
        <p class="hint">Pre-filled for convenience: admin / password123</p>
      </div>
      <button class="btn" type="submit">Sign in</button>
    </form>
    <hr class="divider" />
    <p style="font-size:13px;color:#94a3b8;text-align:center">
      First time? Sign in to get your 2FA QR code.
    </p>
  `));
});

// ---------------------------------------------------------------------------
// POST /login — validate credentials, redirect to 2FA setup / verify
// ---------------------------------------------------------------------------
app.post('/login', (req, res) => {
  const { username, password } = req.body;
  if (username !== USERNAME || password !== PASSWORD) {
    return res.redirect('/?error=Invalid+username+or+password.');
  }
  res.redirect('/setup');
});

// ---------------------------------------------------------------------------
// GET /setup — show QR code + manual secret
// ---------------------------------------------------------------------------
app.get('/setup', async (req, res) => {
  const qrDataUrl = await QRCode.toDataURL(otpauthUrl, {
    width: 220,
    margin: 2,
    color: { dark: '#0f172a', light: '#ffffff' },
  });

  res.send(page('2FA Setup', `
    <h1>Set up two-factor authentication</h1>
    <p>Scan this QR code with <strong>MF Authenticator</strong> (or any TOTP app).</p>

    <div class="qr-wrap">
      <img src="${qrDataUrl}" width="220" height="220" alt="QR code" />
    </div>

    <h2>Can't scan? Enter manually</h2>
    <div class="mono">${SECRET}</div>
    <p class="hint" style="margin-top:8px">
      Issuer: <strong>${ISSUER}</strong> &nbsp;·&nbsp;
      Account: <strong>${ACCOUNT_LABEL}</strong> &nbsp;·&nbsp;
      Algorithm: SHA-1 &nbsp;·&nbsp; Digits: 6 &nbsp;·&nbsp; Period: 30s
    </p>

    <hr class="divider" />

    <h2>Verify setup</h2>
    <p>Enter the 6-digit code from your app to confirm it's working.</p>
    <form method="POST" action="/setup/verify" style="margin-top:14px">
      <div class="field">
        <label>One-time code</label>
        <input type="text" name="code" maxlength="6" inputmode="numeric"
               pattern="[0-9]{6}" placeholder="000 000"
               autocomplete="one-time-code" autofocus />
        <div id="timer-bar" style="width:100%"></div>
        <div id="countdown"></div>
      </div>
      <button class="btn" type="submit">Verify &amp; continue</button>
    </form>
    <form method="GET" action="/" style="margin-top:10px">
      <button class="btn btn-outline" type="submit">← Back to login</button>
    </form>
  `));
});

// ---------------------------------------------------------------------------
// POST /setup/verify — validate code from setup page
// ---------------------------------------------------------------------------
app.post('/setup/verify', (req, res) => {
  const code = (req.body.code || '').replace(/\s/g, '');
  const valid = authenticator.verify({ token: code, secret: SECRET });

  if (!valid) {
    return res.redirect('/setup?error=1');
  }
  res.redirect('/dashboard');
});

// redirect back to setup with error flag
app.get('/setup', async (req, res) => {
  // already handled above — this handles ?error=1 via the same route
  // (Express uses the first matching handler; this is unreachable)
});

// ---------------------------------------------------------------------------
// GET /dashboard — protected page (no real session; just for demo)
// ---------------------------------------------------------------------------
app.get('/dashboard', (req, res) => {
  res.send(page('Dashboard', `
    <h1>✅ You're in!</h1>
    <p>Two-factor authentication is working correctly.</p>

    <hr class="divider" />

    <h2>Account details</h2>
    <table style="font-size:14px;width:100%;border-collapse:collapse">
      <tr>
        <td style="padding:6px 0;color:#64748b;width:40%">Username</td>
        <td><strong>${USERNAME}</strong></td>
      </tr>
      <tr>
        <td style="padding:6px 0;color:#64748b">Issuer</td>
        <td><strong>${ISSUER}</strong></td>
      </tr>
      <tr>
        <td style="padding:6px 0;color:#64748b">Account</td>
        <td><strong>${ACCOUNT_LABEL}</strong></td>
      </tr>
      <tr>
        <td style="padding:6px 0;color:#64748b">2FA status</td>
        <td><span class="badge badge-success">Active</span></td>
      </tr>
    </table>

    <hr class="divider" />

    <h2>Test a code live</h2>
    <p>Enter any code from your authenticator to verify it's in sync.</p>
    <form id="live-form" style="margin-top:14px">
      <div class="row">
        <input type="text" name="code" id="live-code" maxlength="6"
               inputmode="numeric" pattern="[0-9]{6}"
               placeholder="000 000" autocomplete="one-time-code"
               style="flex:1" />
        <button class="btn" type="submit"
                style="width:auto;margin:0;padding:12px 20px">
          Check
        </button>
      </div>
      <div id="timer-bar" style="width:100%;margin-top:8px"></div>
      <div id="countdown"></div>
      <div id="live-result" style="margin-top:12px;font-size:14px;font-weight:600"></div>
    </form>

    <form method="GET" action="/" style="margin-top:24px">
      <button class="btn btn-outline" type="submit">← Sign out</button>
    </form>

    <script>
      document.getElementById('live-form').addEventListener('submit', async (e) => {
        e.preventDefault();
        const code = document.getElementById('live-code').value.replace(/\\s/g, '');
        const res = await fetch('/api/verify', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ code }),
        });
        const { valid, serverTime } = await res.json();
        const el = document.getElementById('live-result');
        el.textContent = valid
          ? '✅ Valid — code accepted'
          : '❌ Invalid — code rejected (or expired)';
        el.style.color = valid ? '#065f46' : '#991b1b';
        document.getElementById('live-code').value = '';
      });
    </script>
  `));
});

// ---------------------------------------------------------------------------
// POST /api/verify — JSON endpoint for live code checking
// ---------------------------------------------------------------------------
app.post('/api/verify', (req, res) => {
  const code = (req.body.code || '').replace(/\s/g, '');
  const valid = authenticator.verify({ token: code, secret: SECRET });
  res.json({
    valid,
    serverTime: new Date().toISOString(),
    window: Math.floor(Date.now() / 1000 / 30),
  });
});

// ---------------------------------------------------------------------------
// Start
// ---------------------------------------------------------------------------
const PORT = 3000;
app.listen(PORT, () => {
  console.log(`\n  MF TestApp running at http://localhost:${PORT}\n`);
  console.log(`  Credentials : ${USERNAME} / ${PASSWORD}`);
  console.log(`  TOTP secret : ${SECRET}`);
  console.log(`  otpauth URL : ${otpauthUrl}\n`);
});
