# trend-detect の読み取り（2026-12-13 00:32:52 JST・読むだけ）

## ソース 1〜46 行（定数）
```
 *   B. Hashtag search: see HASHTAGS list
 *   C. Competitor accounts: see COMPETITORS list
 *   - PER_ITEM_TIMEOUT_MS (default 12s) — hashtag/account 個別 scrape の hard cap
 *   - HASHTAGS を優先度高 core 12個に絞る (元 24)
const MIN_LIKES = parseInt(process.env.MIN_LIKES || "5", 10);
const MAX_AGE_HOURS = parseInt(process.env.MAX_AGE_HOURS || "12", 10);
const MAX_PER_SOURCE = parseInt(process.env.MAX_PER_SOURCE || "5", 10);
const MAX_OUTPUT = parseInt(process.env.MAX_OUTPUT || "30", 10);
const PER_ITEM_TIMEOUT_MS = parseInt(process.env.PER_ITEM_TIMEOUT_MS || "12000", 10);
const HASHTAGS = [
const COMPETITORS = [
const EARLY_EXIT_COUNT = parseInt(process.env.EARLY_EXIT_COUNT || "20", 10);
```

## ソース 56〜150 行（記事の読み取り）
```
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
  const a = ageHours(postedAt);
  if (a <= 0.5) return 3.0;
  if (a <= 2) return 2.0;
  if (a <= 6) return 1.0;
  if (a <= 12) return 0.4;
  return 0.1;
}

function velocityBonus(engagement, postedAt) {
  const a = Math.max(0.1, ageHours(postedAt));
  if (!isFinite(a)) return 1.0;
  const eph = engagement / a;
  if (eph > 10) return 2.0;
  if (eph > 3) return 1.3;
  return 1.0;
}

function computeScore(item) {
  const eng = (item.like_count || 0) + (item.reply_count || 0) * 3 + (item.retweet_count || 0) * 5;
  return Math.round(eng * ageDecay(item.posted_at) * velocityBonus(eng, item.posted_at) * 10) / 10;
}

async function scrapeTimelinePage(page, label) {
  await page.waitForSelector('article[data-testid="tweet"]', { timeout: 4500 }).catch(() => null);
  await page.waitForTimeout(500);
  for (let i = 0; i < 2; i++) {
    await page.evaluate(() => window.scrollBy(0, 1500));
    await page.waitForTimeout(400);
  }
  const items = await page.$$eval('article[data-testid="tweet"]', (articles) => {
    const parseNum = (str) => {
      if (!str) return 0;
      const enM = str.match(/(\d+(?:[.,]\d+)?)\s*([KkMm])\b/);
      if (enM) {
        let n = parseFloat(enM[1].replace(/,/g, ""));
        if (/k/i.test(enM[2])) n *= 1000;
        if (/m/i.test(enM[2])) n *= 1000000;
        return Math.round(n);
      }
      const jpM = str.match(/(\d+(?:[.,]\d+)?)\s*(万|億)/);
      if (jpM) {
        let n = parseFloat(jpM[1].replace(/,/g, ""));
        if (jpM[2] === "万") n *= 10000;
        if (jpM[2] === "億") n *= 100000000;
        return Math.round(n);
      }
      const plM = str.match(/(\d+(?:,\d+)*)/);
      if (plM) return parseInt(plM[1].replace(/,/g, ""), 10);
      return 0;
    };
    return articles.map(a => {
      const social = a.querySelector('[data-testid="socialContext"]')?.textContent || "";
      if (/(リポスト|reposted|retweeted)/i.test(social)) return null;
      const ev = a.querySelector('time');
      const ts = ev?.getAttribute("datetime");
      const text = a.querySelector('[data-testid="tweetText"]')?.innerText || "";
      const link = a.querySelector('a[href*="/status/"]')?.getAttribute("href") || "";
      const m = link.match(/\/([^/]+)\/status\/(\d+)/);
      const author = m ? m[1] : null;
      const tweetId = m ? m[2] : null;

      const likeAria = a.querySelector('[data-testid="like"], [data-testid="unlike"]')?.getAttribute("aria-label") || "";
      const replyAria = a.querySelector('[data-testid="reply"]')?.getAttribute("aria-label") || "";
      const retweetAria = a.querySelector('[data-testid="retweet"], [data-testid="unretweet"]')?.getAttribute("aria-label") || "";

      const likes = parseNum(likeAria);
      const replies = parseNum(replyAria);
      const retweets = parseNum(retweetAria);

      if (!tweetId || !text) return null;
      return {
        tweet_url: `https://x.com/${author}/status/${tweetId}`,
        text: text.slice(0, 500),
        author,
        like_count: likes,
        reply_count: replies,
        retweet_count: retweets,
        posted_at: ts,
      };
    }).filter(Boolean);
```

## 検索ページで読めた値（先頭 5 件）
```
[
 {
  "like": "0件のいいね。いいねする\n",
  "reply": "0件の返信。返信する\n",
  "time": null,
  "text": "レシート登録で1日最大20円\n1ヶ月(30日)で600円貯ま",
  "link": "/ooomilkii/status/2131773709220553105",
  "social": ""
 },
 {
  "like": "0件のいいね。いいねする\n",
  "reply": "0件の返信。返信する\n",
  "time": null,
  "text": "americanexpress.com/ja-jp/refe",
  "link": "/messon_efoot/status/2131773699695210514",
  "social": ""
 },
 {
  "like": "0件のいいね。いいねする\n",
  "reply": "0件の返信。返信する\n",
  "time": null,
  "text": "今だけ2,000ポイントもらえる招待コードは【391979】",
  "link": "/kgm2world/status/2131773642078110130",
  "social": ""
 },
 {
  "like": "0件のいいね。いいねする\n",
  "reply": "1件の返信。返信する\n",
  "time": null,
  "text": "【アメックス・ゴールドプリファードが気になってる方へ】\n\n最",
  "link": "/messon_efoot/status/2131773500620943569",
  "social": ""
 },
 {
  "like": "0件のいいね。いいねする\n",
  "reply": "0件の返信。返信する\n",
  "time": null,
  "text": "懸賞にゃんダフルは、無料で始められるポイントサイト😊\n\nア",
  "link": "/shanshan1131890/status/2131772871739625675",
  "social": ""
 }
]
```
