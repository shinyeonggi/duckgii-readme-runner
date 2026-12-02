import { chromium } from 'playwright';
const OUT = process.env.OUT;
const browser = await chromium.launch();
const page = await browser.newPage({ viewport: { width: 1440, height: 900 }, deviceScaleFactor: 2 });
await page.goto('http://localhost:5173', { waitUntil: 'networkidle', timeout: 120000 });
await page.waitForTimeout(1500);
await page.screenshot({ path: `${OUT}/08-first-screen.png` });
try {
  await page.locator('button.example').first().click();
  await page.waitForSelector('.error-inline, .error-banner, .message.assistant .answer', { timeout: 90000 }).catch(() => {});
  await page.waitForTimeout(4000);
  await page.screenshot({ path: `${OUT}/09-ask-without-key.png` });
  const txt = await page.locator('body').innerText();
  console.log('BODY_AFTER_ASK', txt.slice(0, 2000));
} catch (e) { console.log('ASK_FAIL', e.message); }
await browser.close();
