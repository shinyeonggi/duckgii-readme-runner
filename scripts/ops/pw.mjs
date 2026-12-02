// 사용법: node pw.mjs <url> <out.png> [full]
//        node pw.mjs login <loginUrl> <user> <pass> <outLogin.png> <outDash.png>
//        node pw.mjs login-goto <loginUrl> <user> <pass> <targetUrl> <out.png>
import { chromium } from 'playwright';
const a = process.argv.slice(2);
const browser = await chromium.launch();
const ctx = await browser.newContext({ ignoreHTTPSErrors: true, viewport: { width: 1280, height: 800 }, locale: 'ko-KR' });
const page = await ctx.newPage();
async function login(url, user, pass) {
  await page.goto(url, { waitUntil: 'networkidle' });
  await page.fill('#user_login', user);
  await page.fill('#user_pass', pass);
  await Promise.all([page.waitForLoadState('networkidle'), page.click('#wp-submit')]);
  await page.waitForTimeout(1500);
}
if (a[0] === 'login') {
  const [, url, user, pass, out1, out2] = a;
  await page.goto(url, { waitUntil: 'networkidle' });
  await page.fill('#user_login', user);
  await page.fill('#user_pass', 'xxxxxxxx');
  await page.screenshot({ path: out1 });
  await page.fill('#user_pass', pass);
  await Promise.all([page.waitForLoadState('networkidle'), page.click('#wp-submit')]);
  await page.waitForTimeout(1500);
  await page.screenshot({ path: out2 });
  console.log('after login:', page.url());
} else if (a[0] === 'login-goto') {
  const [, url, user, pass, target, out] = a;
  await login(url, user, pass);
  await page.goto(target, { waitUntil: 'networkidle' });
  await page.waitForTimeout(1000);
  await page.screenshot({ path: out });
  console.log('ok', target);
} else {
  const [url, out, full] = a;
  await page.goto(url, { waitUntil: 'networkidle' });
  await page.waitForTimeout(1000);
  await page.screenshot({ path: out, fullPage: full === 'full' });
  console.log('ok', url, await page.title());
}
await browser.close();
