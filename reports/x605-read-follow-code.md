# フォローのコードを読む（2026-12-06 15:04 JST・読むだけ・$0）

## 1. follow-handle.js の 2 行目（全文）
```
/* x352: X のアクションの間隔待ち（x-action-pacer）。空かなければ押さずに終わる */ { const _r=require("child_process").spawnSync(process.execPath,["/Users/ny/.openclaw/workspace/lib/x-action-pacer.cjs","until","follow","150"],{stdio:["ignore","ignore","i
nherit"]}); if(_r.status===3){console.log(JSON.stringify({ok:false,step:"paced",error:"X のアクションの間隔待ちで空かなかった（x-action-pacer）"}));process.exit(1);} }
```

## 2. competitor-follower-follow.js 100〜200 行
```
      });
      for (const h of newOnes) handles.add(h);
      if (handles.size === lastSize) stableCount++;
      else stableCount = 0;
      lastSize = handles.size;
      await page.evaluate(() => window.scrollBy(0, 800));
      await page.waitForTimeout(2000);
    }
  } catch (e) {
    log(`scrape err: ${e.message}`);
  } finally {
    await page.close(); await browser.close();
  }
  return [...handles];
}

(async () => {
  // 🆕 2026-06-07: 日曜(0)・月曜(1) はFB率0%のためスキップ
  const todayDate = new Date();
  const todayDow = todayDate.getDay();
  if ((todayDow === 0 || todayDow === 1) && !process.env.FORCE_RUN) {
    log(`=== competitor-follower SKIP (day=${todayDow}, Sun/Mon skip policy) ===`);
    process.exit(0);
  }

  const dayIndex = Math.floor(todayDate.getTime() / 86400000) % COMPETITORS.length;
  const competitor = COMPETITORS[dayIndex];
  log(`=== competitor-follower start: target=@${competitor} (day-rotation index=${dayIndex}/${COMPETITORS.length-1}) cap=${DAILY_CAP} ===`);

  const followed = getFollowedHandles();
  let scrapedHandles = [];
  try {
    scrapedHandles = await scrapeFollowers(competitor);
  } catch (e) {
    log(`scrape failure: ${e.message}`);
    await slackPost(`<@${OWNER_USER_ID}> 🌐 Tier B competitor-follower: scrape失敗 @${competitor} (${e.message})`);
    process.exit(2);
  }
  log(`scraped ${scrapedHandles.length} followers from @${competitor}`);

  const targets = scrapedHandles.filter(h => !followed.has(h.toLowerCase())).slice(0, DAILY_CAP);
  log(`new targets (after dedup): ${targets.length}`);

  if (targets.length === 0) {
    await slackPost(`<@${OWNER_USER_ID}> 🌐 Tier B (@${competitor}): 全 follower 既 follow か対象なし、skip`);
    return;
  }

  const results = [];
  for (const h of targets) {
    try {
      const out = execSync(`/usr/local/bin/node ${FOLLOW_HANDLE} ${h}`, { encoding: "utf8", timeout: 240000, maxBuffer: 2*1024*1024 });
      const r = JSON.parse(out.trim().split("\n").pop());
      results.push({ handle: h, ok: r.ok, info: r });
      log(`  @${h}: ${r.ok ? "✅" : "❌ " + (r.reason || r.error || "unknown")}`);
      if (r.ok) {
        try {
          const rf = fs.existsSync(REPLY_FOLLOWERS_PATH) ? JSON.parse(fs.readFileSync(REPLY_FOLLOWERS_PATH, "utf8")) : {};
          rf[h] = {
            followed_at: new Date().toISOString(),
            followback_status: "pending",
            followers_at_follow: (r.profile && typeof r.profile.follower_count === "number") ? r.profile.follower_count : null,
            following_at_follow: (r.profile && typeof r.profile.following_count === "number") ? r.profile.following_count : null,
            phase_at_follow: (typeof r.phase === "number") ? r.phase : null,
            source: `competitor-follower:${competitor}`,
            verified: (r.profile && typeof r.profile.verified === "boolean") ? r.profile.verified : null,
          };
          fs.writeFileSync(REPLY_FOLLOWERS_PATH, JSON.stringify(rf, null, 2));
        } catch (e) { log(`    rf-write err: ${e.message}`); }
      }
    } catch (e) {
      results.push({ handle: h, ok: false, error: e.message.slice(0, 200) });
      log(`  @${h}: ❌ exec err`);
    }
    await new Promise(r => setTimeout(r, FOLLOW_GAP_MS));
  }

  const ok = results.filter(r => r.ok).length;
  await slackPost(`<@${OWNER_USER_ID}> 🌐 Tier B competitor-follower 完了: @${competitor} の follower から ${ok}/${results.length} follow OK (scraped=${scrapedHandles.length})`);
  log(`=== end: ${ok}/${results.length} OK ===`);
})();
```

## 3. hashtag-follow.js 92〜150 行
```
  log(`=== hashtag-follow start (cap=${DAILY_CAP}) ===`);

  // 1. trend-detect 実行
  let detectOut;
  try {
    detectOut = execSync(`/usr/local/bin/node ${TREND_DETECT}`, { encoding: "utf8", maxBuffer: 32 * 1024 * 1024, timeout: 420000 });
  } catch (e) {
    log(`trend-detect failed: ${e.message} | stderr: ${(e.stderr||"").toString().slice(0,500)}`);
    process.exit(2);
  }
  let candidates = [];
  try {
    const o = JSON.parse(detectOut.trim().split("\n").pop());
    candidates = o.candidates || [];
  } catch (e) {
    log(`trend-detect output parse failed`); process.exit(3);
  }
  log(`trend candidates: ${candidates.length}`);

  // 2. authors unique + 除外
  const followed = getFollowedHandles();
  const seenAuthors = new Set();
  const targets = [];
  for (const c of candidates) {
    const a = (c.author || "").replace(/^@/, "");
    if (!a) continue;
    if (seenAuthors.has(a.toLowerCase())) continue;
    if (followed.has(a.toLowerCase())) continue;
    seenAuthors.add(a.toLowerCase());
    targets.push({ author: a, ...c });
  }
  log(`unique new authors: ${targets.length}`);

  // 3. cap check (今日既に follow した数を 2 source から合算)
  const alreadyTodayA = todayFollowCountFrom(FOLLOWED_PATH);
  const alreadyTodayB = todayFollowCountFrom(REPLY_FOLLOWERS_PATH);
  const usedToday = alreadyTodayA + alreadyTodayB;
  const remaining = Math.max(0, DAILY_CAP - usedToday);  // ※ Tier A 内の cap、他 source とは別計算がベターだがまず合算 conservative
  log(`today already follows: ${usedToday} (A:${alreadyTodayA}+B:${alreadyTodayB}) / DAILY_CAP=${DAILY_CAP} / remaining=${remaining}`);

  if (remaining <= 0) {
    log("cap reached, exit");
    await slackPost(`<@${OWNER_USER_ID}> 🏷️ Tier A hashtag-follow: cap到達でskip (today=${usedToday}/${DAILY_CAP})`);
    return;
  }

  const picks = targets.slice(0, remaining);
  log(`picks: ${picks.length} authors`);

  // 4. follow 実行
  const results = [];
  for (const p of picks) {
    try {
      // 2026-10-12 x278: 認証済みの投稿者だけをフォローする（HASHTAG_REQUIRE_VERIFIED=0 で従来どおり）
      const out = execSync(`/usr/local/bin/node ${FOLLOW_HANDLE} ${p.author}`, { encoding: "utf8", timeout: 240000, maxBuffer: 2 * 1024 * 1024, env: Object.assign({}, process.env, { FOLLOW_REQUIRE_VER
      const r = JSON.parse(out.trim().split("\n").pop());
      results.push({ author: p.author, ok: r.ok, info: r });
      log(`  @${p.author}: ${r.ok ? "✅" : "❌ " + (r.reason || r.error || "unknown")}`);

```

## 4. trend-detect.js 先頭 70 行と candidates を作る行
```
#!/usr/bin/env node
/**
 * trend-detect.js (v3 2026-08-02: overall timeout + cache fallback)
 * Discover trending posts via 2 sources:
 *   B. Hashtag search: see HASHTAGS list
 *   C. Competitor accounts: see COMPETITORS list
 *
 * v3 changes (2026-08-02, from prod hang incident 08-01):
 *   - OVERALL_TIMEOUT_MS (default 90s) — Promise.race で main() 全体を bounded
 *   - PER_ITEM_TIMEOUT_MS (default 12s) — hashtag/account 個別 scrape の hard cap
 *   - trend-cache.json に latest_success 保存 → hang / error 時 stale で return
 *   - CDP connect timeout も 15s → 8s に短縮
 *   - HASHTAGS を優先度高 core 12個に絞る (元 24)
 */
const { chromium } = require("playwright-core");
const fs = require("fs");

const CDP_URL = process.env.CHROME_CDP_URL || "http://127.0.0.1:18810";
const CACHE_PATH = "/Users/ny/.openclaw/workspace/data/trend-cache.json";
const MIN_LIKES = parseInt(process.env.MIN_LIKES || "5", 10);
const MAX_AGE_HOURS = parseInt(process.env.MAX_AGE_HOURS || "12", 10);
const MAX_PER_SOURCE = parseInt(process.env.MAX_PER_SOURCE || "5", 10);
const MAX_OUTPUT = parseInt(process.env.MAX_OUTPUT || "30", 10);
const OVERALL_TIMEOUT_MS = parseInt(process.env.OVERALL_TIMEOUT_MS || "180000", 10);
const PER_ITEM_TIMEOUT_MS = parseInt(process.env.PER_ITEM_TIMEOUT_MS || "12000", 10);

const HASHTAGS = [
  "節約", "ポイ活", "お得情報", "ふるさと納税", "還元", 
  "新NISA", "PayPay", "楽天経済圏", "楽天ポイント", "dポイント", 
  "Vポイント", "節約術", "家計簿", "貯金", "クレジットカード", 
  "電子マネー"
];

const COMPETITORS = [
  "tokufree3",
  "money_yossy",
  "haiji_doctor",
  "POIKATSU_OTAKE",
  "okamiler_pn",
];

const EARLY_EXIT_COUNT = parseInt(process.env.EARLY_EXIT_COUNT || "20", 10);

function out(obj) { console.log(JSON.stringify(obj)); }

function loadCache() {
  if (!fs.existsSync(CACHE_PATH)) return { seen_urls: [], latest_success: null };
  const c = JSON.parse(fs.readFileSync(CACHE_PATH, "utf8"));
  if (!c.seen_urls) c.seen_urls = [];
  return c;
}
function saveCache(c) {
  const tmp = CACHE_PATH + ".tmp";
  fs.writeFileSync(tmp, JSON.stringify(c, null, 2));
  fs.renameSync(tmp, CACHE_PATH);
}

function withTimeout(promise, ms, label) {
  return Promise.race([
    promise,
    new Promise((_, reject) => setTimeout(() => reject(new Error(`timeout ${ms}ms: ${label}`)), ms))
  ]);
}

function ageHours(postedAt) {
  if (!postedAt) return Infinity;
  return (Date.now() - new Date(postedAt).getTime()) / 3600000;
}

function ageDecay(postedAt) {
...
20:const MIN_LIKES = parseInt(process.env.MIN_LIKES || "5", 10);
65:function ageHours(postedAt) {
70:function ageDecay(postedAt) {
71:  const a = ageHours(postedAt);
79:function velocityBonus(engagement, postedAt) {
80:  const a = Math.max(0.1, ageHours(postedAt));
82:  const eph = engagement / a;
90:  return Math.round(eng * ageDecay(item.posted_at) * velocityBonus(eng, item.posted_at) * 10) / 10;
93:async function scrapeTimelinePage(page, label) {
94:  await page.waitForSelector('article[data-testid="tweet"]', { timeout: 4500 }).catch(() => null);
95:  await page.waitForTimeout(500);
97:    await page.evaluate(() => window.scrollBy(0, 1500));
98:    await page.waitForTimeout(400);
100:  const items = await page.$$eval('article[data-testid="tweet"]', (articles) => {
136:      const likes = parseNum(likeAria);
145:        like_count: likes,
155:async function scrapeHashtag(page, hashtag) {
157:  await page.goto(url, { waitUntil: "domcontentloaded", timeout: 10000 });
158:  return scrapeTimelinePage(page, `hashtag:${hashtag}`);
161:async function scrapeAccount(page, handle) {
163:  await page.goto(url, { waitUntil: "domcontentloaded", timeout: 10000 });
164:  return scrapeTimelinePage(page, `account:${handle}`);
172:  const page = _w.page;
181:      const items = await withTimeout(scrapeHashtag(page, tag), PER_ITEM_TIMEOUT_MS, `hashtag:${tag}`);
183:        .filter(x => x.like_count >= MIN_LIKES && ageHours(x.posted_at) <= MAX_AGE_HOURS)
184:        .map(x => ({ ...x, score: computeScore(x), age_hours: Math.round(ageHours(x.posted_at) * 10) / 10 }))
185:        .sort((a, b) => b.score - a.score)
189:      console.error(`hashtag ${tag} failed:`, e.message);
195:      const items = await withTimeout(scrapeAccount(page, handle), PER_ITEM_TIMEOUT_MS, `account:${handle}`);
197:        .filter(x => ageHours(x.posted_at) <= MAX_AGE_HOURS)
```

## 5. 競合の一覧（COMPETITORS・ハンドルは伏せる）
```
34:const COMPETITORS = [
86:    const listPath = process.env.COMPETITOR_VERIFIED_ONLY === "0" ? "<伏せ>" : "<伏せ>";
125:  const dayIndex = Math.floor(todayDate.getTime() / 86400000) % COMPETITORS.length;
126:  const competitor = COMPETITORS[dayIndex];
127:  log(`=== competitor-follower start: target=@${competitor} (day-rotation index=${dayIndex}/${COMPETITORS.length-1}) cap=${DAILY_CAP} ===`);
```
