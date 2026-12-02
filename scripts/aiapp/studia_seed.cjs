// CI 전용: Google 로그인 대신 테스트 사용자와 세션 행을 만든다. 앱 코드는 바꾸지 않는다.
require('dotenv').config();
const { PrismaClient } = require('@prisma/client');
const { PrismaBetterSqlite3 } = require('@prisma/adapter-better-sqlite3');
const p = new PrismaClient({ adapter: new PrismaBetterSqlite3({ url: process.env.DATABASE_URL }) });
(async () => {
  const u = await p.user.create({ data: { name: 'Demo Student', email: 'demo@example.com' } });
  await p.session.create({ data: { sessionToken: 'demo-session-token', userId: u.id, expires: new Date(Date.now() + 86400000) } });
  console.log('seeded', u.id);
  await p.$disconnect();
})().catch((e) => { console.error(e); process.exit(1); });
