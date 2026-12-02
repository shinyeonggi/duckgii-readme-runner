// out/chang-bbo 의 실제 실행 결과로 README용 이미지를 assets/chang-bbo/ 에 만든다.
// 터미널 이미지는 txt에서 렌더링하고, 웹 화면은 이미 찍은 PNG를 복사한다.
import { chromium } from 'playwright';
import fs from 'node:fs';
import path from 'node:path';
import { renderTerm } from './term_render.mjs';
const ROOT = process.argv[2];
const SRC = path.join(ROOT, 'out/chang-bbo');
const DST = path.join(ROOT, 'assets/chang-bbo');
fs.mkdirSync(DST, { recursive: true });
const rd = (f) => fs.readFileSync(path.join(SRC, f), 'utf8');
const DIM = (s) => `\x1b[2m${s}\x1b[0m`;
const b = await chromium.launch();
const p = await b.newPage({ deviceScaleFactor: 2 });
const R = (text, title, name) => renderTerm(p, text, { title, out: path.join(DST, name + '.png') });
await R(rd('01-versions.txt'), '터미널: 도구 버전 확인', '01-versions');
await R(rd('02-clone.txt'), '터미널: 코드 받기', '02-clone');
await R(rd('03-help.txt'), '터미널: make help', '03-help');
const ML = rd('04-make.txt').split('\n');
const endEnv = ML.findIndex((l) => /생성됨/.test(l));
await R([ML[0], ...ML.slice(1, endEnv + 1).filter((l) => !/^npm warn install-scripts|^\s*$/.test(l)), DIM('... (Supabase 이미지 내려받는 중) ...')].join('\n'), '터미널: make (1) 패키지 설치, .env.local 생성', '04a-make-install');
const si = ML.findIndex((l) => /Started supabase local/.test(l));
const dbEnd = ML.findIndex((l, i) => i > si && /Database/.test(l)) + 3;
await R([DIM('... (이어서) ...'), ...ML.slice(si - 2, dbEnd + 1), DIM('... (로컬 키 표는 생략) ...')].join('\n'), '터미널: make (2) 로컬 Supabase 시작', '04b-make-supabase');
const ce = ML.findIndex((l) => /docker compose --env-file \.env\.local --profile dev up/.test(l));
await R([DIM('... (앱 이미지 빌드 생략) ...'), ...ML.slice(ce)].join('\n'), '터미널: make (3) 앱 실행', '04c-make-app');
await R(rd('05-env.txt'), '터미널: .env.local 확인', '05-env');
await R(rd('07-ps.txt'), '터미널: 앱 컨테이너 상태', '07-ps');
await R(rd('08-curl.txt'), '터미널: 응답 확인', '08-curl');
await R(rd('21-stop.txt'), '터미널: make stop', '21-stop');
await R(rd('22-fclean.txt'), '터미널: make fclean', '22-fclean');
await b.close();
for (const n of ['13-dev-login-email', '14-mailpit', '15-mail-code', '16-dev-login-code', '17-after-login', '18-idea-new', '19-projects', '20-me', '21b-studio']) {
  fs.copyFileSync(path.join(SRC, n + '.png'), path.join(DST, n + '.png'));
}
console.log(fs.readdirSync(DST).join('\n'));
