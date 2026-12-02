import { chromium } from 'playwright';
const OUT = process.env.OUT;
const browser = await chromium.launch();
const log = async (page, name) => console.log('TEXT', name, (await page.locator('body').innerText()).replace(/\n+/g, ' | ').slice(0, 1500));
const step = async (label, fn) => { try { await fn(); } catch (e) { console.log('STEP_FAIL', label, e.message.split('\n')[0]); } };

const page = await browser.newPage({ viewport: { width: 1440, height: 900 }, deviceScaleFactor: 2 });
await page.goto('http://localhost:5173', { waitUntil: 'networkidle', timeout: 120000 });
await page.waitForTimeout(1500);
await page.screenshot({ path: `${OUT}/08-first-screen.png` });
await log(page, 'first');

await step('typed', async () => {
  await page.getByPlaceholder('Ask about aviation regulations...').fill('What is the minimum age for a private pilot certificate?');
  await page.screenshot({ path: `${OUT}/09a-typed.png` });
  await page.getByRole('button', { name: 'Send' }).click();
  await page.waitForTimeout(400);
  await page.screenshot({ path: `${OUT}/09b-sending.png` });
  await log(page, 'sending');
  await page.waitForTimeout(20000);
  await page.screenshot({ path: `${OUT}/09c-after-20s.png` });
  await log(page, 'after20');
});

await step('example', async () => {
  await page.reload({ waitUntil: 'networkidle' });
  await page.waitForTimeout(1000);
  await page.locator('button.example').nth(1).click();
  await page.waitForTimeout(400);
  await page.screenshot({ path: `${OUT}/09d-example-click.png` });
  await page.waitForTimeout(20000);
  await page.screenshot({ path: `${OUT}/09e-example-after.png` });
  await log(page, 'example');
});

for (const [w, h, name] of [[900, 1100, '11-narrow.png'], [390, 844, '12-mobile.png']]) {
  await step(name, async () => {
    const p = await browser.newPage({ viewport: { width: w, height: h }, deviceScaleFactor: 2 });
    await p.goto('http://localhost:5173', { waitUntil: 'networkidle', timeout: 120000 });
    await p.waitForTimeout(1000);
    await p.screenshot({ path: `${OUT}/${name}`, fullPage: true });
    await p.close();
  });
}
await browser.close();
