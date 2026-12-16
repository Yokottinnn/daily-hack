// ASP の成果（クリック・発生・確定と報酬額）を Mac で読む（affiliate・2026-10-25 利用者のコメント 0dxd6x2bbryrclqjesc3）。LLM 不使用・$0。
//   RESULTS_MODE=shape   … レポート画面の形（表の見出し・行の名前）だけを読む。**数字は全部 # に伏せる**（公開ブランチに出してよい）
//   RESULTS_MODE=collect … 数字を読み、RESULTS_OUT（非公開の置き場）に JSON で書く。**公開ブランチには出さない**
// ログインは asp-sync.mjs が保っている Chrome（CDP 18810）を使う。URL は asp-sync が読んだメニューにあるものだけ（推測しない）。
import { createRequire } from 'node:module';
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';

const PW_DIR = [path.join(os.homedir(), '.openclaw/workspace/node_modules'), path.join(os.homedir(), 'openclaw/node_modules')]
  .find((d) => fs.existsSync(path.join(d, 'playwright-core')));
if (!PW_DIR) { console.log('playwright-core が無い'); process.exit(0); }
const { chromium } = createRequire(path.join(PW_DIR, 'x.js'))('playwright-core');
const MODE = process.env.RESULTS_MODE || 'shape';
const OUT = path.join(process.env.OPS_REPORT_DIR || '/tmp', 'asp-results');
fs.mkdirSync(OUT, { recursive: true });
const NG = /契約者|振込|口座|氏名|会社|様$|さん$|Welcome|ようこそ|こんにちは|@|平素より|ご利用いただき|アカウントを選択|Google アカウント/i;
const hide = (x) => String(x).replace(/[0-9０-９][0-9０-９,，.]*/g, '#').replace(/[A-Za-z0-9_\-]{16,}/g, '［伏せた］');
const lines = [`# ASP の成果の画面（asp-results・${MODE}）`, '', `生成: **${new Date().toISOString()}**`, ''];
process.on('unhandledRejection', (e) => { lines.push(`- ⚠️ 未処理のエラー: ${hide(String(e && e.message || e).split('\n')[0].slice(0, 160))}`); });

// asp-sync のメニューにあった入口（reports/.sync/asp-sync/*.md）。VC ともしもは「レポート」の文字のリンクを辿る
const ENTRY = [
  // 2026-11-12: 利用者「報酬金額だけじゃなくて発生売上も取得して」。A8 で売上（注文金額）の列があるのは「成果別（確定）」だけ（t612 で確かめた）
  { id: 'a8', name: 'A8.net', urls: ['https://media-console.a8.net/report/program/summary', 'https://media-console.a8.net/report/confirmed/program', 'https://media-console.a8.net/report/confirmed/result'] },
  // 2026-11-06: 楽天で初の発生（未確定 1 件）。何がどの店で買われたかを見るため、サマリの画面から「注文明細」「ショップ別」「成果報酬・確定実績」も辿る（利用者「159円の報酬が発生しているみたいだけど、これなに？」）
  { id: 'rakuten', name: '楽天アフィリエイト', urls: ['https://affiliate.rakuten.co.jp/report/summary'], tabs: ['注文明細', 'ショップ別', '成果報酬・確定実績'] },
  { id: 'vc', name: 'バリューコマース', top: 'https://aff.valuecommerce.ne.jp/', link: /^レポート$/ },
  // 2026-11-12: 利用者「Amazonも追加してよ」。ホームの「今月のレポート」（クリック・注文済み・発送済み・紹介料）と、ホームのリンクにある「売上レポート」（t612 で確かめた）
  { id: 'amazon', name: 'Amazon アソシエイト', urls: ['https://affiliate.amazon.co.jp/home', 'https://affiliate.amazon.co.jp/home/reports'] },
  // 2026-11-19: 利用者「AdSense の数字も作戦室で見られるようにして」。ホーム（推定収益額・身元確認のお願い）とレポート（ページビュー・表示回数・クリック）。
  // AdSense の画面は読み込みが遅いので 14 秒待つ（t695・t696 で確かめた）。会社のプロファイルの u/0 で読める（t694）
  { id: 'adsense', name: 'Google AdSense', wait: 14000, urls: ['https://adsense.google.com/adsense/u/0/pub-3805028233672648/home', 'https://adsense.google.com/adsense/u/0/pub-3805028233672648/reporting'] },
  // もしもは 2026-11-02 にメディア登録が削除され、利用者の判断で放置（読まない）
];

const b = await chromium.connectOverCDP(`http://127.0.0.1:${process.env.CDP_PORT || '18810'}`);
const ctx = b.contexts()[0] || (await b.newContext());
const p = await ctx.newPage();
p.on('dialog', (d) => d.dismiss().catch(() => {}));
const go = async (u) => { await p.goto(u, { waitUntil: 'domcontentloaded', timeout: 25000 }).catch((e) => lines.push(`- ⚠️ 開けない ${u}: ${String(e).split('\n')[0]}`)); await p.waitForTimeout(4000); };
const here = () => { try { const u = new URL(p.url()); return u.origin + u.pathname; } catch { return p.url(); } };
const readTables = () => p.evaluate(() => [...document.querySelectorAll('table')].filter((t) => t.getBoundingClientRect().height > 0).slice(0, 6).map((t) => ({
  head: [...t.querySelectorAll('thead th, tr:first-child th')].map((x) => x.innerText.replace(/\s+/g, ' ').trim()).slice(0, 16),
  rows: [...t.querySelectorAll('tbody tr')].slice(0, 40).map((r) => [...r.children].map((c) => c.innerText.replace(/\s+/g, ' ').trim()).slice(0, 16)),
})));
const result = { generatedAt: new Date().toISOString(), asps: {}, reauth: {} };   // reauth: 再ログインの結果（値は入れない）。クラウドからも A8 の失敗の理由を読めるように（2026-12-13）

// 2026-12-05 利用者「また何回もログインするのは辛い。パスワードを保存して、常にログインできるように」。
// AdSense が Google の本人確認（accounts.google.com）に飛ばされたら、Keychain（dailyhack-asp-adsense・アカウント＝ログイン ID）の値で入り直す。値はどこにも書かない
async function googleReauth(page, url) {
  if (!/accounts\.google\.com/.test(page.url())) return 'not-needed';
  let pass = '', user = '';
  try {
    const meta = execFileSync('/usr/bin/security', ['find-generic-password', '-s', 'dailyhack-asp-adsense'], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] });
    user = (meta.match(/"acct"<blob>="([^"]*)"/) || [])[1] || '';
    pass = execFileSync('/usr/bin/security', ['find-generic-password', '-s', 'dailyhack-asp-adsense', '-w'], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] }).replace(/\n$/, '');
  } catch { return 'no-keychain'; }
  if (!pass) return 'no-keychain';
  const idBox = page.locator('input[name=identifier]:visible, input[type=email]:visible').first();
  if (await idBox.count()) { if (!(await idBox.inputValue().catch(() => '')) && user) await idBox.fill(user).catch(() => {}); await idBox.press('Enter').catch(() => {}); }
  else { const next = page.getByRole('button', { name: /次へ|Next/ }).first(); if (await next.count()) await next.click().catch(() => {}); }
  await page.waitForTimeout(4000);
  const pw = page.locator('input[type=password]:visible').first();
  if (!(await pw.count())) return 'no-password-field';
  await pw.click().catch(() => {}); await pw.pressSequentially(pass, { delay: 30 }); await pw.press('Enter').catch(() => {});
  await page.waitForLoadState('domcontentloaded', { timeout: 20000 }).catch(() => {});
  await page.waitForTimeout(6000);
  if (/accounts\.google\.com/.test(page.url())) return /challenge|signin\/v2\/challenge|totp|ipp/.test(page.url()) ? 'second-factor' : 'still-signin';
  await page.goto(url, { waitUntil: 'domcontentloaded', timeout: 25000 }).catch(() => {});
  return 'relogged';
}

// 2026-12-09 利用者「パスコードを保存して、同じ質問をしない」。12/9 の朝、A8 が「ログイン再認証」の画面になり成果を読めなかった。
// asp-probe.mjs・asp-search.mjs と同じく、Keychain（dailyhack-asp-a8・アカウント＝ログイン ID）の値で入り直し、元の画面を開き直す。値はどこにも書かない
async function a8Reauth(page, url) {
  if (!/re-authentication|login/i.test(page.url()) && !(await page.locator('input[type=password]:visible').count())) return 'not-needed';
  let pass = '', user = '';
  try {
    const meta = execFileSync('/usr/bin/security', ['find-generic-password', '-s', 'dailyhack-asp-a8'], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] });
    user = (meta.match(/"acct"<blob>="([^"]*)"/) || [])[1] || '';
    pass = execFileSync('/usr/bin/security', ['find-generic-password', '-s', 'dailyhack-asp-a8', '-w'], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] }).replace(/\n$/, '');
  } catch { return 'no-keychain'; }
  if (!pass) return 'no-keychain';
  const id = page.locator('input[type=text]:visible, input[name=mediaLoginName]:visible').first();
  if ((await id.count()) && !(await id.inputValue().catch(() => 'x')) && user) { await id.click().catch(() => {}); await id.pressSequentially(user, { delay: 30 }); }
  const pw = page.locator('input[type=password]:visible').first();
  // 12/11: 12/9〜12/11 の 3 日、ここで no-password-field だった。入力欄が出るのを最大 10 秒待つ。それでも無ければ、画面に出ている入力欄とボタンの名前（値は出さない）を返す
  await pw.waitFor({ state: 'visible', timeout: 10000 }).catch(() => {});
  // 12/14: 再認証の画面は入力欄が無く「ログインする」のボタンだけ（12/13 の reauth に画面の名前が残っていた）。押して、ログインの入力欄が出るのを待つ
  if (!(await pw.count())) {
    const go = page.getByRole('link', { name: /^ログインする$/ }).or(page.getByRole('button', { name: /^ログインする$/ })).or(page.locator('input[type=submit][value=ログインする]')).first();
    if (await go.count()) {
      await go.click().catch(() => {});
      await page.waitForLoadState('domcontentloaded', { timeout: 20000 }).catch(() => {});
      await pw.waitFor({ state: 'visible', timeout: 15000 }).catch(() => {});
    }
  }
  if (!(await pw.count())) {
    const seen = await page.evaluate(() => {
      const vis = (e) => !!(e.offsetWidth || e.offsetHeight || e.getClientRects().length);
      const ins = [...document.querySelectorAll('input')].filter(vis).map((e) => `input[type=${e.type || 'text'}${e.name ? ' name=' + e.name : ''}${e.placeholder ? ' ph=' + e.placeholder.slice(0, 12) : ''}]`);
      const btns = [...document.querySelectorAll('button, [role=button], input[type=submit], a')].filter(vis).map((b) => (b.innerText || b.value || '').replace(/\s+/g, ' ').trim().slice(0, 14)).filter(Boolean).slice(0, 8);
      return `${(location.origin + location.pathname).slice(0, 90)} ／ 入力欄: ${ins.join(' ') || 'なし'} ／ ボタン: ${btns.join(' | ') || 'なし'}`;
    }).catch(() => '画面を読めない');
    return `no-password-field（${seen}）`;
  }
  await pw.click().catch(() => {}); await pw.fill('').catch(() => {}); await pw.pressSequentially(pass, { delay: 30 });
  await pw.press('Enter').catch(() => {});
  await page.waitForLoadState('domcontentloaded', { timeout: 20000 }).catch(() => {});
  await page.waitForTimeout(4000);
  if (/re-authentication|login/i.test(page.url())) return 'still-signin';
  await page.goto(url, { waitUntil: 'domcontentloaded', timeout: 25000 }).catch(() => {});
  await page.waitForTimeout(2500);
  return 'relogged';
}

try {
  for (const e of ENTRY.filter((x) => !process.env.RESULTS_ONLY || process.env.RESULTS_ONLY.split(',').includes(x.id))) {
    lines.push(`## ${e.name}`, '');
    let urls = e.urls || [];
    if (!urls.length) {
      await go(e.top);
      const findLinks = () => p.evaluate((src) => { const re = new RegExp(src); return [...new Set([...document.querySelectorAll('a[href]')].filter((a) => re.test((a.innerText || '').trim())).map((a) => a.href))].slice(0, 3); }, e.link.source);
      let links = await findLinks();
      // 12/17: バリューコマースは 12/13・12/16 に「レポート」のリンクが 0 件で読めなかった（断続的）。画面の描き終わりを待って 2 回まで探し直す
      for (let t = 0; t < 2 && !links.length; t++) { await p.waitForTimeout(5000); await p.reload({ waitUntil: 'domcontentloaded', timeout: 25000 }).catch(() => {}); await p.waitForTimeout(3000); links = await findLinks(); }
      lines.push(`- 「レポート」のリンク: ${links.length} 件`);
      urls = links;
    }
    result.asps[e.id] = [];
    const followed = new Set();
    for (let ui = 0; ui < urls.length; ui++) {
      const u = urls[ui];
      await go(u);
      if (e.id === 'a8') {
        const r = await a8Reauth(p, u);
        result.reauth.a8 = r;
        if (r !== 'not-needed') lines.push(`- A8 の再ログイン: ${r}`);
      }
      if (e.id === 'adsense') {
        const r = await googleReauth(p, u);
        result.reauth.google = r;
        if (r !== 'not-needed') lines.push(`- Google の再ログイン: ${r}`);
      }
      if (e.wait) await p.waitForTimeout(e.wait);
      // 2026-11-22 利用者「（AdSense の行を）今月にそろえる」。レポートの既定の期間は「今日」なので、「今月」に切り替えてから読む。
      // 期間の一覧が開いていなければ、いま選ばれている期間（「今日」など）のボタンを押して開く。切り替えられたかは range に残す
      let range = null;
      if (e.id === 'adsense' && /\/reporting/.test(u)) {
        // t777: Playwright の filter({visible}) が Mac の版で効かず、押せなかった。画面の中で「今月」とだけ書かれた見えている要素を探し、押せる親（ボタン・チップ・選択肢）を押す
        const clickText = (re) => p.evaluate((src) => {
          const re = new RegExp(src);
          const vis = (e) => { const r = e.getBoundingClientRect(); const cs = getComputedStyle(e); return r.width > 0 && r.height > 0 && cs.visibility !== 'hidden' && cs.display !== 'none'; };
          const els = [...document.querySelectorAll('body *')].filter((e) => re.test((e.innerText || e.textContent || '').trim()) && vis(e));
          els.sort((a, b) => a.querySelectorAll('*').length - b.querySelectorAll('*').length);   // いちばん内側の要素から
          const t = els[0]; if (!t) return '';
          const c = t.closest('button, [role=button], [role=option], [role=radio], [role=tab], [role=menuitem], [role=menuitemradio], material-chip, mat-chip, a') || t;
          c.click(); return (c.tagName + ' ' + (c.getAttribute('role') || '')).trim();
        }, re.source).catch(() => '');
        let how = await clickText(/^今月$/);
        await p.waitForTimeout(3000);
        // t778: 期間はラジオのチップ（material-chip role=radio）。選ばれているものは aria-checked="true"。押すのは「今月」の 1 回だけにする
        const selected = () => p.evaluate(() => {
          const c = [...document.querySelectorAll('[role=radio][aria-checked=true], [role=radio][aria-selected=true], material-chip[selected], material-chip.selected')]
            .map((e) => (e.innerText || '').replace(/check/g, '').trim()).filter(Boolean);
          return c.join('・');
        }).catch(() => '');
        await p.waitForTimeout(8000);
        const sel = await selected();
        lines.push(`- 「今月」を押した: ${how || '押せない'}・選ばれている期間: ${sel || '読めない'}`);
        range = /今月/.test(sel) ? '今月' : `${sel || '不明'}（今月への切り替えに失敗）`;
        lines.push(`- 期間: ${range}`);
      }

      const title = (await p.title()).slice(0, 60);
      const tables = await readTables();
      lines.push(`- 画面: ${here()}（${hide(title)}）・表 ${tables.length} 個`);
      tables.forEach((t, i) => {
        lines.push(`  - 表 ${i + 1}: 見出し「${t.head.map(hide).join(' | ')}」・行 ${t.rows.length}`);
        if (!followed.has(u)) t.rows.slice(0, 8).forEach((r) => { if (!NG.test(r.join(' '))) lines.push(`    - ${r.map(hide).join(' | ').slice(0, 220)}`); });
      });
      if (!tables.length && !followed.has(u)) {
        const txt = await p.evaluate((mainOnly) => (((mainOnly && document.querySelector('[role=main], main')) || document.body).innerText || '').split('\n').map((x) => x.trim()).filter(Boolean).slice(0, 60), e.id === 'adsense');   // AdSense は上のアカウント欄に氏名が出るので本文だけ
        lines.push('  - 表が無い。画面の文字（数字は伏せる）:', ...txt.filter((x) => !NG.test(x)).slice(0, 30).map((x) => `    - ${hide(x).slice(0, 120)}`));
      }
      // 楽天のレポートは表ではなく文字で並ぶ（t340）。collect のときは画面の文字も持つ（数字入り・非公開の置き場にだけ書く）
      const text = MODE === 'collect' ? await p.evaluate((mainOnly) => (((mainOnly && document.querySelector('[role=main], main')) || document.body).innerText || '').split('\n').map((x) => x.trim()).filter(Boolean).slice(0, 400), e.id === 'adsense') : undefined;
      result.asps[e.id].push({ url: here(), title, tables, text, ...(range ? { range } : {}) });
    }
    // タブを文字で押して読む（楽天の「注文明細」などは普通のリンクではなかった・2026-11-06）。商品名が出るので公開の md には件数だけ
    for (const label of e.tabs || []) {
      await go(urls[0]);
      const el = p.getByText(label, { exact: true }).first();
      const ok = await el.click({ timeout: 8000 }).then(() => true).catch(() => false);
      await p.waitForTimeout(5000);
      const tables = ok ? await readTables() : [];
      lines.push(`- タブ「${label}」: ${ok ? '押せた' : '押せない'}・画面 ${here()}・表 ${tables.length} 個${tables.map((t) => '（行 ' + t.rows.length + '）').join('')}`);
      const text = ok && MODE === 'collect' ? await p.evaluate(() => (document.body.innerText || '').split('\n').map((x) => x.trim()).filter(Boolean).slice(0, 400)) : undefined;
      if (ok) result.asps[e.id].push({ url: here(), tab: label, title: (await p.title()).slice(0, 60), tables, text });
    }
    lines.push('');
  }
} catch (err) { lines.push(`- ⚠️ ${hide(String(err).split('\n')[0])}`); }
finally { await p.close().catch(() => {}); }

fs.writeFileSync(path.join(OUT, `${MODE}.md`), lines.join('\n') + '\n');
if (MODE === 'collect' && process.env.RESULTS_OUT) {
  fs.mkdirSync(path.dirname(process.env.RESULTS_OUT), { recursive: true });
  fs.writeFileSync(process.env.RESULTS_OUT, JSON.stringify(result, null, 1) + '\n');   // 数字入り。非公開の置き場にだけ書く
}
console.log(lines.join('\n'));
process.exit(0);
