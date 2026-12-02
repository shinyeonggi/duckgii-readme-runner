import { chromium } from 'playwright';
const OUT = process.env.OUT;
const PDF = process.env.PDF;
const browser = await chromium.launch();
const ctx = await browser.newContext({ viewport: { width: 1440, height: 900 }, deviceScaleFactor: 2 });
const page = await ctx.newPage();
const snap = async (name) => { await page.waitForTimeout(1500); await page.screenshot({ path: `${OUT}/${name}` }); console.log('SHOT', name, page.url()); };
const body = async (label) => console.log(label, (await page.locator('body').innerText()).slice(0, 1500));

await page.goto('http://localhost:3000/', { waitUntil: 'networkidle', timeout: 180000 });
await snap('08-login.png');
await body('LOGIN');

await ctx.addCookies([{ name: 'authjs.session-token', value: 'demo-session-token', domain: 'localhost', path: '/', httpOnly: true, sameSite: 'Lax' }]);
await page.goto('http://localhost:3000/', { waitUntil: 'networkidle', timeout: 180000 });
await snap('09-library-empty.png');
await body('LIBRARY');

try {
  await page.locator('input[type=file]').first().setInputFiles(PDF);
  await page.waitForSelector('a[href^="/study/"]', { timeout: 180000 });
  await snap('10-uploaded.png');
  await body('UPLOADED');
  await page.locator('a[href^="/study/"]').first().click();
  await page.waitForLoadState('networkidle', { timeout: 120000 });
  await page.waitForTimeout(4000);
  await snap('11-range-select.png');
  await body('RANGE');
  const btn = page.getByRole('button', { name: /start|시작/i }).last();
  await btn.click();
  await page.waitForTimeout(15000);
  await snap('12-after-start.png');
  await body('AFTER_START');
  const begin = page.getByRole('button', { name: /begin|start|시작/i }).last();
  if (await begin.count()) {
    await begin.click();
    await page.waitForTimeout(20000);
    await snap('13-viewer.png');
    await body('VIEWER');
  }
} catch (e) { console.log('FLOW_FAIL', e.message); await snap('99-fail.png'); }
await browser.close();
