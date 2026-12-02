// 공개 페이지 캡처: node pub.mjs <news|blog> <outDir>
import { chromium } from 'playwright';
const [which, dir] = process.argv.slice(2);
const browser = await chromium.launch();
const ctx = await browser.newContext({ viewport: { width: 1280, height: 800 }, deviceScaleFactor: 2, colorScheme: 'dark', locale: 'ko-KR' });
const page = await ctx.newPage();
const wait = ms => page.waitForTimeout(ms);
async function shot(url, name, opts = {}) {
  try {
    await page.goto(url, { waitUntil: 'networkidle', timeout: 60000 });
    await wait(opts.wait || 1500);
    await page.screenshot({ path: `${dir}/${name}.png`, clip: opts.clip });
    console.log('ok', name);
  } catch (e) { console.log('fail', name, e.message); }
}
if (which === 'news') {
  const N = 'https://knowing-bagel-55f.notion.site/254e8e10756f8067bd04d6cde4751818';
  await shot('https://github.com/duckgii/news-scraper-bot', '06-fork', { clip: { x: 0, y: 0, width: 1280, height: 520 } });
  await shot('https://github.com/duckgii/news-scraper-bot/actions', '10-actions');
  await shot('https://github.com/duckgii/news-scraper-bot/actions/workflows/daily-news.yml', '11-workflow');
  await shot('https://github.com/duckgii/news-scraper-bot/blob/main/.github/workflows/daily-news.yml', '16-workflow-file');
  await shot(N, '12-notion-list', { wait: 4000 });
  try {
    await page.getByText('경제 뉴스 요약 - 2025-08-20').first().click();
    await wait(4000);
    await page.screenshot({ path: `${dir}/13-notion-page.png` }); console.log('ok 13');
    await page.getByText('미국 증시 하락').first().click({ position: { x: -20, y: 8 }, force: true }).catch(() => {});
    await wait(1200);
    await page.screenshot({ path: `${dir}/14-notion-issue.png` }); console.log('ok 14');
    await page.mouse.move(640, 500); await page.mouse.wheel(0, 2600); await wait(1500);
    await page.screenshot({ path: `${dir}/15-notion-articles.png` }); console.log('ok 15');
  } catch (e) { console.log('notion fail', e.message); }
} else if (which === 'blog') {
  await shot('https://duckgii.github.io/', '10-site-home', { wait: 2500 });
  await shot('https://duckgii.github.io/posts/briefing-2026-12-02/', '11-site-post', { wait: 2500 });
  await shot('https://duckgii.github.io/about/', '12-site-about', { wait: 2500 });
  await shot('https://duckgii.github.io/tags/', '13-site-tags', { wait: 2500 });
  await shot('https://duckgii.github.io/archives/', '14-site-archives', { wait: 2500 });
  await shot('https://github.com/duckgii/duckgii.github.io/actions', '15-deploy-actions');
}
await browser.close();
