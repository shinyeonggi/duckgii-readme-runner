// chang-bbo 화면 캡처: 비로그인 화면 + 개발용 이메일 코드 로그인 후 화면
import { chromium } from 'playwright';
const OUT = process.argv[2];
const base = 'http://localhost:3000';
const b = await chromium.launch();
const p = await b.newPage({ viewport: { width: 1280, height: 800 }, locale: 'ko-KR' });
async function go(path, name, full = false) {
  try { await p.goto(base + path, { waitUntil: 'networkidle', timeout: 90000 }); } catch (e) { console.log('goto', path, e.message); }
  await p.waitForTimeout(2500);
  await p.screenshot({ path: `${OUT}/${name}.png`, fullPage: full });
  console.log('saved', name, p.url());
}
async function firstIdea() {
  const hrefs = await p.$$eval('a[href^="/ideas/"]', as => as.map(a => a.getAttribute('href')));
  return hrefs.find(h => /^\/ideas\/[^/]+$/.test(h) && h !== '/ideas/new');
}
await go('/', '10-home', true);
await go('/ideas', '11-ideas', true);
let idea = await firstIdea();
if (idea) await go(idea, '11b-idea-detail-guest', true);
await go('/login', '12-login');
const email = 'demo@example.ac.kr';
try {
  await p.locator('details summary').first().click();
  await p.waitForTimeout(500);
  await p.locator('details input').first().fill(email);
  await p.screenshot({ path: `${OUT}/13-dev-login-email.png` });
  await p.locator('details button').first().click();
  await p.waitForTimeout(4000);
  let code = null;
  for (let i = 0; i < 10 && !code; i++) {
    try {
      const list = await (await fetch('http://127.0.0.1:54324/api/v1/messages')).json();
      const m = (list.messages || [])[0];
      if (m) {
        const msg = await (await fetch(`http://127.0.0.1:54324/api/v1/message/${m.ID}`)).json();
        const mm = (msg.Text || msg.HTML || '').match(/\b(\d{6})\b/);
        if (mm) code = mm[1];
      }
    } catch (e) { console.log('mail', e.message); }
    if (!code) await p.waitForTimeout(2000);
  }
  console.log('code found', !!code);
  const mp = await b.newPage({ viewport: { width: 1280, height: 800 } });
  try { await mp.goto('http://127.0.0.1:54324', { waitUntil: 'networkidle', timeout: 30000 }); await mp.waitForTimeout(1500); } catch (e) {}
  await mp.screenshot({ path: `${OUT}/14-mailpit.png` });
  try { const link = mp.locator('a[href*="view"], a.message, #message-page a').first(); if (await link.count()) { await link.click(); await mp.waitForTimeout(2000); await mp.screenshot({ path: `${OUT}/15-mail-code.png` }); } } catch (e) { console.log('mail view', e.message); }
  if (code) {
    await p.locator('details input').last().fill(code);
    await p.screenshot({ path: `${OUT}/16-dev-login-code.png` });
    await p.locator('details button').last().click();
    await p.waitForTimeout(5000);
    await p.screenshot({ path: `${OUT}/17-after-login.png`, fullPage: true });
    console.log('after login', p.url());
    idea = idea || await firstIdea();
    if (idea) await go(idea, '17b-idea-detail-login', true);
    await go('/ideas/new', '18-idea-new', true);
    await go('/projects', '19-projects', true);
    await go('/me', '20-me', true);
  }
  const st = await b.newPage({ viewport: { width: 1280, height: 800 } });
  try { await st.goto('http://127.0.0.1:54323', { waitUntil: 'networkidle', timeout: 60000 }); await st.waitForTimeout(3000); } catch (e) {}
  await st.screenshot({ path: `${OUT}/21b-studio.png` });
} catch (e) { console.log('login flow', e.message); await p.screenshot({ path: `${OUT}/99-login-error.png` }); }
await b.close();
