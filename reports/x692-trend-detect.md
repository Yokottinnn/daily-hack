# trend-detect の絞り込みと実行（2026-12-13 00:18:22 JST・読むだけ）

## ソース 150〜225 行
```
    }).filter(Boolean);
  });
  return items.map(x => ({ ...x, source: label }));
}

async function scrapeHashtag(page, hashtag) {
  const url = `https://x.com/search?q=${encodeURIComponent("#" + hashtag)}&f=live`;
  await page.goto(url, { waitUntil: "domcontentloaded", timeout: 10000 });
  return scrapeTimelinePage(page, `hashtag:${hashtag}`);
}

async function scrapeAccount(page, handle) {
  const url = `https://x.com/${handle}`;
  await page.goto(url, { waitUntil: "domcontentloaded", timeout: 10000 });
  return scrapeTimelinePage(page, `account:${handle}`);
}

async function realMain() {
  // 2026-08-09: 専用ウィンドウ。Jordanのウィンドウに触れない。
  const { openWorkTab } = require("./lib/work-window.js");
  const _w = await openWorkTab("trend-detect");
  const browser = _w.browser;
  const page = _w.page;

  const cache = loadCache();
  const seen = new Set(cache.seen_urls);
  const all = [];

  for (const tag of HASHTAGS) {
    if (all.length >= EARLY_EXIT_COUNT) { console.error(`early exit: hashtag loop, all=${all.length}`); break; }
    try {
      const items = await withTimeout(scrapeHashtag(page, tag), PER_ITEM_TIMEOUT_MS, `hashtag:${tag}`);
      const filtered = items
        .filter(x => x.like_count >= MIN_LIKES && ageHours(x.posted_at) <= MAX_AGE_HOURS)
        .map(x => ({ ...x, score: computeScore(x), age_hours: Math.round(ageHours(x.posted_at) * 10) / 10 }))
        .sort((a, b) => b.score - a.score)
        .slice(0, MAX_PER_SOURCE);
      all.push(...filtered);
    } catch (e) {
      console.error(`hashtag ${tag} failed:`, e.message);
    }
  }
  for (const handle of COMPETITORS) {
    if (all.length >= EARLY_EXIT_COUNT * 1.5) { console.error(`early exit: account loop, all=${all.length}`); break; }
    try {
      const items = await withTimeout(scrapeAccount(page, handle), PER_ITEM_TIMEOUT_MS, `account:${handle}`);
      const filtered = items
        .filter(x => ageHours(x.posted_at) <= MAX_AGE_HOURS)
        .map(x => ({ ...x, score: computeScore(x), age_hours: Math.round(ageHours(x.posted_at) * 10) / 10 }))
        .sort((a, b) => b.score - a.score)
        .slice(0, MAX_PER_SOURCE);
      all.push(...filtered);
    } catch (e) {
      console.error(`account ${handle} failed:`, e.message);
    }
  }

  await page.close().catch(() => {});
  await browser.close().catch(() => {});

  const unique = [];
  const seenNow = new Set();
  for (const x of all) {
    if (seen.has(x.tweet_url) || seenNow.has(x.tweet_url)) continue;
    seenNow.add(x.tweet_url);
    unique.push(x);
  }

  for (const u of seenNow) cache.seen_urls.push(u);
  if (cache.seen_urls.length > 500) cache.seen_urls = cache.seen_urls.slice(-500);

  const ranked = unique.sort((a, b) => b.score - a.score).slice(0, MAX_OUTPUT);
  const result = { ok: true, count: ranked.length, candidates: ranked };

  if (ranked.length > 0) {
    cache.latest_success = { ts: new Date().toISOString(), payload: result };
```

## 実行（最大 150 秒で打ち切る）
```
/var/folders/qm/dwxlvygj76q_fq054b8jrrr80000gn/T//ops-tasks/x692-run-trend-detect.sh: line 18: 51560 Terminated: 15          ( "$NODE_BIN" scripts/trend-detect.js > "$RDIR/.x692.out" 2> "$RDIR/.x692.err" )
経過 150 秒
--- 標準エラー（末尾 40 行）
--- 出力（頭 1500 字）
{"ok":true,"count":0,"candidates":[]}

--- candidates の件数
0
```
