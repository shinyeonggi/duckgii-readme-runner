// node snap.mjs <url> <out.png> [width] [height]
import { chromium } from 'playwright';
const [,, url, out, w = '1280', h = '800'] = process.argv;
const b = await chromium.launch();
const p = await b.newPage({ viewport: { width: +w, height: +h }, locale: 'ko-KR' });
try { await p.goto(url, { waitUntil: 'networkidle', timeout: 60000 }); } catch (e) { console.log('goto:', e.message); }
await p.waitForTimeout(2000);
await p.screenshot({ path: out });
console.log('saved', out);
await b.close();
