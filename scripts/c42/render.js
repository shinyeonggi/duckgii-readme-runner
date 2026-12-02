// c42: scripts/c42/txt/<레포>/<이름>.txt 를 터미널 창 모양 PNG로 렌더링해 assets/<레포>/<이름>.png 로 저장
// txt 첫 줄이 "#title: ..." 이면 창 제목, "#max: N" 이면 최대 줄 수
const fs = require('fs');
const path = require('path');
const { chromium } = require('playwright');
const fsp = { writeFile: (p, b) => fs.promises.writeFile(p, b) };
const termRender = (function(fs){ return (function () {
  const PAL = ['#1e1e1e','#ff5f56','#5af78e','#f3f99d','#57c7ff','#ff6ac1','#9aedfe','#f1f1f0'];
  const BRIGHT = ['#686868','#ff5f56','#5af78e','#f3f99d','#57c7ff','#ff6ac1','#9aedfe','#ffffff'];
  function esc(s) { return s.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;'); }
  function ansiToHtml(text) {
    text = text.replace(/\r\n/g, '\n').replace(/\x1b\][^\x07]*\x07/g, '').replace(/\x1b\[[0-9;?]*[ABCDHJKlh]/g, '');
    // 줄 안의 \r 처리: 마지막 덮어쓰기만 남김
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
          else if (c >= 30 && c <= 37) st.fg = (st.bold ? BRIGHT : PAL)[c - 30] === '#1e1e1e' ? '#888' : PAL[c - 30];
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
  return async function termRender(page, text, opts = {}) {
    const title = opts.title || 'zsh';
    let lines = text.replace(/\s+$/,'').split('\n');
    const maxLines = opts.maxLines || 45;
    if (lines.length > maxLines) {
      const head = Math.floor(maxLines * 0.6), tail = maxLines - head - 1;
      lines = [...lines.slice(0, head), `\x1b[2m... (${lines.length - head - tail}줄 생략) ...\x1b[0m`, ...lines.slice(-tail)];
    }
    const body = ansiToHtml(lines.join('\n'));
    const width = opts.width || 920;
    const html = `<!doctype html><html><head><meta charset="utf-8"><style>
      html,body{margin:0;background:transparent}
      .wrap{padding:18px;background:transparent;display:inline-block}
      .win{width:${width}px;border-radius:10px;overflow:hidden;box-shadow:0 10px 30px rgba(0,0,0,.35);background:#1e1f29;border:1px solid #3a3b47}
      .bar{height:34px;background:#2b2c38;display:flex;align-items:center;padding:0 14px;position:relative}
      .dot{width:12px;height:12px;border-radius:50%;margin-right:8px}
      .t{position:absolute;left:0;right:0;text-align:center;color:#a9abb8;font:13px -apple-system,BlinkMacSystemFont,"Apple SD Gothic Neo",sans-serif}
      pre{margin:0;padding:16px 18px 18px;color:#e6e6e6;font:13.5px/1.5 "SF Mono",Menlo,Monaco,"D2Coding","Apple SD Gothic Neo",monospace;white-space:pre-wrap;word-break:break-all}
    </style></head><body><div class="wrap" id="cap"><div class="win"><div class="bar">
      <span class="dot" style="background:#ff5f56"></span><span class="dot" style="background:#ffbd2e"></span><span class="dot" style="background:#27c93f"></span>
      <span class="t">${esc(title)}</span></div><pre>${body}</pre></div></div></body></html>`;
    await page.evaluate(h => { document.open(); document.write(h); document.close(); }, html);
    await page.waitForTimeout ? await page.waitForTimeout(150) : null;
    const buf = await page.locator('#cap').screenshot({ type: 'png', omitBackground: true });
    if (opts.out) await fs.writeFile(opts.out, buf);
    return buf;
  };
})();
})(fsp);
(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage({ deviceScaleFactor: 2 });
  await page.goto('about:blank');
  const root = 'scripts/c42/txt';
  for (const repo of fs.readdirSync(root)) {
    for (const f of fs.readdirSync(path.join(root, repo)).filter(f => f.endsWith('.txt'))) {
      let txt = fs.readFileSync(path.join(root, repo, f), 'utf8');
      let title = 'Terminal', maxLines = 45;
      const lines = txt.split('\n');
      while (lines[0] && lines[0].startsWith('#')) {
        const l = lines.shift();
        if (l.startsWith('#title: ')) title = l.slice(8);
        if (l.startsWith('#max: ')) maxLines = Number(l.slice(6));
      }
      txt = lines.join('\n');
      fs.mkdirSync(path.join('assets', repo), { recursive: true });
      const out = path.join('assets', repo, f.replace(/\.txt$/, '.png'));
      await termRender(page, txt, { title, out, maxLines });
      console.log('rendered', out);
    }
  }
  await browser.close();
})();
