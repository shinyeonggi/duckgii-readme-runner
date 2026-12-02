import { chromium } from 'playwright';
const OUT = process.env.OUT;
const PDF = process.env.PDF;
const browser = await chromium.launch();
const ctx = await browser.newContext({ viewport: { width: 1440, height: 900 }, deviceScaleFactor: 2 });
const page = await ctx.newPage();
const BASE = 'http://localhost:3000';
const snap = async (name, opts = {}) => { await page.waitForTimeout(opts.wait ?? 1500); await page.screenshot({ path: `${OUT}/${name}`, fullPage: !!opts.full }); console.log('SHOT', name, page.url()); console.log('TEXT', name, (await page.locator('body').innerText()).replace(/\n+/g, ' | ').slice(0, 1200)); };
const step = async (label, fn) => { try { await fn(); } catch (e) { console.log('STEP_FAIL', label, e.message.split('\n')[0]); try { await page.screenshot({ path: `${OUT}/fail-${label}.png` }); } catch {} } };
const btn = (re) => page.getByRole('button', { name: re });

await step('login', async () => {
  await page.goto(BASE + '/', { waitUntil: 'networkidle', timeout: 180000 });
  await snap('08-login.png');
  await page.getByText('한국어', { exact: true }).first().click();
  await snap('08b-login-ko.png');
  await page.getByText('EN', { exact: true }).first().click();
  await page.waitForTimeout(500);
});

await ctx.addCookies([{ name: 'authjs.session-token', value: 'demo-session-token', domain: 'localhost', path: '/', httpOnly: true, sameSite: 'Lax' }]);

await step('library', async () => {
  await page.goto(BASE + '/', { waitUntil: 'networkidle', timeout: 180000 });
  await snap('09-library-empty.png');
});
await step('folder', async () => {
  await btn(/New Folder/).click();
  await page.getByPlaceholder('Folder name').fill('Data Structures');
  await snap('10-new-folder.png', { wait: 500 });
  await btn(/^Create$/).click();
  await snap('11-folder-created.png');
  await page.getByRole('button', { name: /Data Structures/ }).first().click();
  await snap('12-in-folder.png');
});
await step('upload', async () => {
  await page.locator('input[type=file]').first().setInputFiles(PDF);
  await page.waitForTimeout(300);
  await page.screenshot({ path: `${OUT}/13a-uploading.png` });
  await page.waitForURL(/\/study\//, { timeout: 180000 });
  await page.getByText('Select what you want to study').waitFor({ timeout: 120000 });
  await snap('13-range-select.png', { wait: 3000 });
});
await step('prelearning', async () => {
  await btn(/Start studying/).click();
  await page.waitForTimeout(3000);
  await page.screenshot({ path: `${OUT}/14a-prelearning-loading.png` });
  await snap('14-prelearning.png', { wait: 15000 });
});
await step('viewer', async () => {
  await btn(/Begin studying/).click();
  await snap('15-viewer.png', { wait: 20000 });
  await btn(/^Next$/).first().click();
  await snap('16-viewer-page2.png', { wait: 12000 });
});
await step('chat', async () => {
  await btn(/Ask AI/).first().click();
  await snap('17-chat-open.png');
  await page.getByPlaceholder('Ask a question').fill('What is the time complexity of bubble sort?');
  await btn(/^Send$/).last().click();
  await snap('18-chat-answer.png', { wait: 15000 });
  const close = btn(/^Close$/);
  if (await close.count()) await close.first().click();
});
await step('feedback', async () => {
  await btn(/Page feedback/).first().click();
  await page.getByPlaceholder(/What's off/).fill('The second bullet on this page is a bit hard to follow.');
  await snap('19-feedback-modal.png');
  await btn(/^Cancel$/).last().click();
});
await step('review', async () => {
  await btn(/Final Review|Review/).first().click();
  await snap('20-review.png', { wait: 20000 });
  await snap('20b-review-full.png', { wait: 500, full: true });
});
await step('library2', async () => {
  await page.goto(BASE + '/', { waitUntil: 'networkidle', timeout: 120000 });
  await page.getByRole('button', { name: /Data Structures/ }).first().click();
  await snap('21-library-with-doc.png', { wait: 2500 });
  await page.getByText('한국어', { exact: true }).first().click();
  await snap('22-library-ko.png');
  await page.getByText('EN', { exact: true }).first().click();
});
await step('contact', async () => {
  await page.goto(BASE + '/contact', { waitUntil: 'networkidle', timeout: 120000 });
  await snap('23-contact.png');
  await snap('23b-contact-full.png', { wait: 300, full: true });
});
await step('admin', async () => {
  await page.goto(BASE + '/admin', { waitUntil: 'networkidle', timeout: 120000 });
  await snap('24-admin.png', { wait: 3000 });
  await snap('24b-admin-full.png', { wait: 300, full: true });
  await page.goto(BASE + '/feedback', { waitUntil: 'networkidle', timeout: 120000 });
  await snap('25-feedback-list.png', { wait: 3000 });
});
await step('signout', async () => {
  await page.goto(BASE + '/', { waitUntil: 'networkidle', timeout: 120000 });
  await btn(/Sign out/).click();
  await page.waitForURL(/login/, { timeout: 60000 });
  await snap('26-signed-out.png');
});
await browser.close();
