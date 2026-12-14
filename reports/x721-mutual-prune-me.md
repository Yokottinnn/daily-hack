# mutual-prune の自分のハンドル読み取り（2026-12-15 01:24:03 JST・読むだけ）

## mutual-prune.js 90〜152 行
```
    if (seen.size === last) stable++; else stable = 0;
    last = seen.size;
    await page.mouse.wheel(0, 2600);
    await page.waitForTimeout(1200);
  }
  return seen;
}

// プロフィールから「フォロワー数」「最終投稿日時」「認証済みか」を読む。
// **読めなかった項目は null を返す。推測で埋めない。**
async function readProfile(page, handle) {
  await page.goto("https://x.com/" + handle, { waitUntil: "domcontentloaded", timeout: 30000 });
  // x224: 空のページは開き直す（2026-10-03。空のページで「ボタンが無い」「フォロワー数が読めない」になっていた）
  { const ok = () => page.waitForSelector('[data-testid="UserName"], [data-testid="emptyState"]', { timeout: 12000 }).then(() => true).catch(() => false);
    if (!(await ok())) { log("  @" + handle + ": ページが空。開き直す"); await page.reload({ waitUntil: "domcontentloaded", timeout: 30000 }).catch(() => {}); await ok(); } }
  await page.waitForTimeout(3500 + Math.floor(Math.random() * 1500));   // x224: 続けて開きすぎない
  return await page.evaluate(() => {
    const res = { followersText: null, lastPost: null, verified: false, protected: false };
    const a = document.querySelector('a[href$="/verified_followers"]') ||
              document.querySelector('a[href$="/followers"]');
    if (a) res.followersText = (a.innerText || "").trim();
    // x283: フォロー中の数も読む
    const fw = document.querySelector('a[href$="/following"]');
    res.followingText = fw ? (fw.innerText || "").trim() : null;
    // 固定ツイートが混ざるので**最新の 1 件**を取る
    const ts = Array.from(document.querySelectorAll("article time[datetime]"))
      .map((t) => t.getAttribute("datetime")).filter(Boolean);
    if (ts.length) {
      const ms = ts.map((x) => new Date(x).getTime()).filter((n) => isFinite(n) && n > 0);
      if (ms.length) res.lastPost = new Date(Math.max.apply(null, ms)).toISOString();
    }
    res.verified = !!document.querySelector('[data-testid="UserName"] svg[aria-label]');
    res.protected = !!document.querySelector('[data-testid="UserName"] svg[aria-label*="鍵"]');
    return res;
  });
}

(async () => {
  log("=== mutual-prune start (dry=" + DRY + " max=" + MAXN + " inactive=" + INACTIVE_DAYS +
      "d ratio=" + RATIO + " absMin=" + ABS_MIN + " grace=" + GRACE_DAYS + "d) ===");

  let b;
  try { b = await chromium.connectOverCDP(CDP, { timeout: 15000 }); }
  catch (e) { log("CDP に繋がらない: " + String(e.message).slice(0, 120)); return; }
  const ctx = b.contexts()[0];
  if (!ctx) { log("context が無い。何もしない。"); return; }
  const page = await ctx.newPage();

  let me = null, myFollowers = null;
  try {
    await page.goto("https://x.com/home", { waitUntil: "domcontentloaded", timeout: 30000 });
    await page.waitForTimeout(3000);
    if (/login|i\/flow/.test(page.url())) { log("**ログインが切れている。何もしない。**"); await page.close(); return; }
    me = await page.evaluate(() => {
      const a = document.querySelector("[data-testid=AppTabBar_Profile_Link]");
      const m = a && (a.getAttribute("href") || "").match(/^\/([^/?#]+)$/);
      return m ? m[1] : null;
    });
  } catch (e) { log("/home を開けない: " + String(e.message).slice(0, 100)); await page.close(); return; }
  if (!me) { log("**自分のハンドルが読めない。何もしない。**"); await page.close(); return; }

  // 自分のフォロワー数。**読めなければ「格下」判定を丸ごと使わない。**
  try {
```

## ハンドルを読む箇所（mutual-prune・follow-balance）
```
/Users/ny/.openclaw/workspace/scripts/mutual-prune.js:138:  let me = null, myFollowers = null;
/Users/ny/.openclaw/workspace/scripts/mutual-prune.js:143:    me = await page.evaluate(() => {
/Users/ny/.openclaw/workspace/scripts/mutual-prune.js:144:      const a = document.querySelector("[data-testid=AppTabBar_Profile_Link]");
/Users/ny/.openclaw/workspace/scripts/follow-balance.js:215:  let me = null;
/Users/ny/.openclaw/workspace/scripts/follow-balance.js:219:    { const ok = () => page.waitForSelector('[data-testid=AppTabBar_Profile_Link]', { timeout: 15000 }).then(() => true).catch(() => false);
/Users/ny/.openclaw/workspace/scripts/follow-balance.js:222:    me = await page.evaluate(() => {
/Users/ny/.openclaw/workspace/scripts/follow-balance.js:223:      const a = document.querySelector("[data-testid=AppTabBar_Profile_Link]");
/Users/ny/.openclaw/workspace/scripts/follow-balance.js:229:  if (!me) { me = process.env.SELF_HANDLE || "heng_ji31590"; log("自分のハンドルが画面から読めない → " + me + " を使う（x395）"); }
```

## shim が付ける印（ハンドルに関するもの）
```
```
