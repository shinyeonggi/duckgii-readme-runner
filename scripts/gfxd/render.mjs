// out/<레포>/*.txt 를 터미널 창 모양 PNG로 렌더링한다 (gfx 그룹 README용)
import { chromium } from 'playwright';
import fs from 'node:fs';
import path from 'node:path';
const ROOT = process.env.GITHUB_WORKSPACE || process.cwd();
process.chdir(ROOT);
const PAL = ['#1e1e1e','#ff5f56','#5af78e','#f3f99d','#57c7ff','#ff6ac1','#9aedfe','#f1f1f0'];
const BRIGHT = ['#686868','#ff5f56','#5af78e','#f3f99d','#57c7ff','#ff6ac1','#9aedfe','#ffffff'];
function esc(s) { return s.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;'); }
function ansiToHtml(text) {
  text = text.replace(/\r\n/g, '\n').replace(/\x1b\][^\x07]*\x07/g, '').replace(/\x1b\[[0-9;?]*[ABCDHJKlh]/g, '');
  text = text.split('\n').map(l => { const p = l.split('\r'); return p[p.length - 1] || p.filter(Boolean).pop() || ''; }).join('\n');
  let out = '', st = { fg: null, bold: false, dim: false, ul: false }, open = false;
  const parts = text.split(/(\x1b\[[0-9;]*m)/);
  const style = () => {
    const s = [];
    if (st.fg) s.push('color:' + st.fg);
    if (st.bold) s.push('font-weight:700');
    if (st.dim) s.push('opacity:.65');
    if (st.ul) s.push('text-decoration:underline');
    return s.join(';');
  };
  for (const p of parts) {
    const m = p.match(/^\x1b\[([0-9;]*)m$/);
    if (m) {
      const codes = (m[1] || '0').split(';').map(Number);
      for (let i = 0; i < codes.length; i++) {
        const c = codes[i];
        if (c === 0) st = { fg: null, bold: false, dim: false, ul: false };
        else if (c === 1) st.bold = true; else if (c === 2) st.dim = true; else if (c === 4) st.ul = true;
        else if (c === 22) { st.bold = false; st.dim = false; } else if (c === 24) st.ul = false;
        else if (c >= 30 && c <= 37) st.fg = PAL[c - 30] === '#1e1e1e' ? '#888' : PAL[c - 30];
        else if (c >= 90 && c <= 97) st.fg = BRIGHT[c - 90];
        else if (c === 39) st.fg = null;
        else if (c === 38 && codes[i + 1] === 5) { i += 2; }
        else if (c === 38 && codes[i + 1] === 2) { st.fg = `rgb(${codes[i+2]},${codes[i+3]},${codes[i+4]})`; i += 4; }
      }
      if (open) { out += '</span>'; open = false; }
      const s = style(); if (s) { out += `<span style="${s}">`; open = true; }
    } else out += esc(p.replace(/\x1b\[[0-9;]*[a-zA-Z]/g, ''));
  }
  if (open) out += '</span>';
  return out;
}
const P = '\x1b[1;32m$\x1b[0m ';
function prep(text, t = {}) {
  if (t.stripTimeout) text = text.replace(/timeout 10 /g, '');
  if (t.splitCat) {
    const lines = text.replace(/\s+$/, '').split('\n');
    const m = lines[0].match(/cat (\S+); (?:timeout 10 )?(\.\/miniRT \S+)/);
    if (m) {
      const body = lines.slice(1);
      const msg = body.filter(x => x.startsWith('miniRT:'));
      const content = body.filter(x => !x.startsWith('miniRT:') && x !== '');
      text = `${P}cat ${m[1]}\n${content.join('\n')}\n${P}${m[2]}\n${msg.join('\n')}\n`;
    }
  }
  let lines = text.replace(/\s+$/, '').split('\n');
  const maxLines = t.maxLines || 30;
  if (lines.length > maxLines) {
    const head = Math.floor(maxLines * 0.6), tail = maxLines - head - 1;
    lines = [...lines.slice(0, head), `\x1b[2m... (${lines.length - head - tail}줄 생략) ...\x1b[0m`, ...lines.slice(-tail)];
  }
  return lines.join('\n');
}
function html(title, body) {
  return `<!doctype html><html><head><meta charset="utf-8"><style>
  html,body{margin:0;background:transparent}
  .wrap{padding:18px;display:inline-block}
  .win{width:920px;border-radius:10px;overflow:hidden;box-shadow:0 10px 30px rgba(0,0,0,.35);background:#1e1f29;border:1px solid #3a3b47}
  .bar{height:34px;background:#2b2c38;display:flex;align-items:center;padding:0 14px;position:relative}
  .dot{width:12px;height:12px;border-radius:50%;margin-right:8px}
  .t{position:absolute;left:0;right:0;text-align:center;color:#a9abb8;font:13px "Noto Sans CJK KR","Noto Sans",sans-serif}
  pre{margin:0;padding:16px 18px 18px;color:#e6e6e6;font:13.5px/1.5 "DejaVu Sans Mono","Noto Sans Mono CJK KR",monospace;white-space:pre-wrap;word-break:break-all}
  </style></head><body><div class="wrap" id="cap"><div class="win"><div class="bar">
  <span class="dot" style="background:#ff5f56"></span><span class="dot" style="background:#ffbd2e"></span><span class="dot" style="background:#27c93f"></span>
  <span class="t">${esc(title)}</span></div><pre>${body}</pre></div></div></body></html>`;
}
const manifest = JSON.parse(fs.readFileSync('scripts/gfxd/manifest.json', 'utf8'));
const browser = await chromium.launch();
const page = await browser.newPage({ deviceScaleFactor: 2, viewport: { width: 1000, height: 800 } });
for (const it of manifest) {
  try {
    const raw = it.text !== undefined ? it.text.split('$ ').join(P) : fs.readFileSync(it.src, 'utf8');
    const body = ansiToHtml(prep(raw, it));
    await page.setContent(html(it.title, body));
    fs.mkdirSync(path.dirname(it.out), { recursive: true });
    await page.locator('#cap').screenshot({ path: it.out, omitBackground: true });
    console.log('rendered', it.out);
  } catch (e) { console.log('FAILED', it.out, e.message); }
}
await browser.close();
