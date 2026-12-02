// AutoTEA V2 로컨 화면 캡처. 구글 로그인 대신 데모 사용자 JWT를 직접 만들어 넣는다(로컨 검증용).
import { chromium } from 'playwright';
import crypto from 'node:crypto';
const OUT = process.argv[2];
const userId = Number(process.argv[3] || 1);
const secret = process.env.JWT_SECRET;
const b64 = (o) => Buffer.from(typeof o === 'string' ? o : JSON.stringify(o)).toString('base64url');
const now = Math.floor(Date.now() / 1000);
const head = b64({ alg: 'HS512' }), body = b64({ sub: String(userId), email: 'demo@example.com', iat: now, exp: now + 3600 });
const sig = crypto.createHmac('sha512', Buffer.from(secret, 'utf8')).update(`${head}.${body}`).digest('base64url');
const token = `${head}.${body}.${sig}`;
const user = { token, userId, email: 'demo@example.com', displayName: 'README 데모', pictureUrl: null };
const b = await chromium.launch();
const p = await b.newPage({ viewport: { width: 1280, height: 860 }, locale: 'ko-KR' });
await p.addInitScript(([t, u]) => { localStorage.setItem('autotea_token', t); localStorage.setItem('autotea_user', u); }, [token, JSON.stringify(user)]);
const shot = async (n) => { await p.waitForTimeout(1500); await p.screenshot({ path: `${OUT}/${n}.png`, fullPage: true }); console.log('saved', n, p.url()); };
try {
  await p.goto('http://localhost:5174/', { waitUntil: 'networkidle', timeout: 60000 });
  await shot('20-projects-empty');
  await p.fill('#case-name', 'README 예시 공정');
  await p.fill('#case-description', '실행 가이드 캡처용 예시 프로젝트');
  await shot('21-project-form');
  await p.click('button[type=submit]');
  await p.waitForTimeout(2500);
  await shot('22-project-created');
  await p.click('.project-list-item a');
  await p.waitForLoadState('networkidle');
  await shot('23-tab-run');
  const tabs = p.locator('.tabs .tab');
  const n = await tabs.count();
  const names = ['23-tab-run', '24-tab-cost', '25-tab-utility', '26-tab-stream'];
  for (let i = 1; i < n; i++) { await tabs.nth(i).click(); await p.waitForLoadState('networkidle'); await shot(names[i] || `2${3 + i}-tab-${i}`); }
  console.log('tabs', await tabs.allTextContents());
} catch (e) { console.log('error', e.message); await p.screenshot({ path: `${OUT}/29-error.png`, fullPage: true }); }
await b.close();
