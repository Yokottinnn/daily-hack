# 投稿画面が開かない原因（2026-12-11 21:51:51 JST・読むだけ・$0）

## 1. post-via-playwright.js の先頭
```js
#!/usr/bin/env node
/**
 * post-via-playwright.js v3 (2026-05-15: GraphQL response 捕捉、main post の tweet_id 確実取得)
 * Args: <text-base64> [<image-path>]
 * Output: {ok, tweet_id?, url?, error?, step?, image_attached?, captured_via?}
 */
const { chromium } = require("playwright-core");
const fs = require("fs");

const CDP_URL = process.env.CHROME_CDP_URL || "http://127.0.0.1:18810";
const X_PROFILE_USERNAME = "heng_ji31590";
const COMPOSE_URL = "https://x.com/compose/post";
const TIMELINE_URL = `https://x.com/${X_PROFILE_USERNAME}`;

function out(obj) { console.log(JSON.stringify(obj)); }

// 2026-06-12: 文字化け投稿事故対策 — base64 decode + UTF-8 + 文字列 strict validation
const { decodeBase64Safe, weightedLength } = require("./lib/text-safety");

async function main() {
  const arg = process.argv[2];
  if (!arg) { out({ ok: false, error: "missing text arg (base64)" }); process.exit(1); }
  const decoded = decodeBase64Safe(arg);
  if (!decoded.ok) {
    out({ ok: false, step: "text-safety", error: "decode/validation failed", reason: decoded.reason, details: decoded.details });
    process.exit(1);
  }
  const text = decoded.text;
  // 2026-05-21: multi-image support — accept comma-separated list, X allows up to 4 images
  const imagePathArg = process.argv[3] || null;
  const imagePaths = (imagePathArg && imagePathArg !== "null") ? imagePathArg.split(",").map(p => p.trim()).filter(Boolean) : [];
  const imagePath = imagePaths[0] || null;  // backward compat
  // 2026-05-20: CHAR_ONLY guard — bare-character images rejected by user (low quality)
  const isCharOnly = imagePaths.some(p => p.includes("/character-library/"));
  if (isCharOnly) { console.warn("[post-via-playwright] CHAR_ONLY image refused:", imagePaths.find(p => p.includes("/character-library/"))); }
  const hasImage = imagePaths.length > 0 && !isCharOnly && imagePaths.every(p => fs.existsSync(p));
  if (imagePaths.length > 10) { console.error("[post-via-playwright] max 10 images (2026-11-22 x541: confirmed 10 in the composer), got " + imagePaths.length); process.exit(1); }

  let browser, context, page;
  let step = "connect";
  try {
    browser = await chromium.connectOverCDP(CDP_URL, { timeout: 15000 });
    const contexts = browser.contexts();
    if (contexts.length === 0) { out({ ok: false, step, error: "no contexts" }); process.exit(1); }
    context = contexts[0];
    page = await context.newPage();
    // 2026-05-31 fix: dialog 自動 dismiss (notification permission 等で Playwright が死ぬ問題回避)
    page.on("dialog", d => { d.dismiss().catch(() => {}); });

    step = "navigate-compose";
    await page.goto(COMPOSE_URL, { waitUntil: "domcontentloaded", timeout: 30000 });

    step = "wait-textarea";
    // 2026-07-06: X UI render 遅延で 20s timeout 発生 → 5s pre-wait + 30s に緩和 (post-comment.js と同様)
    await page.waitForTimeout(5000);
    const textareaSelector = 'div[data-testid^="tweetTextarea_"][contenteditable="true"]';
    await page.waitForSelector(textareaSelector, { timeout: 30000 });

    step = "focus-and-type";
    const ta = await page.$(textareaSelector);
    await ta.click();
    await page.keyboard.insertText(text);
    await page.waitForTimeout(800);

    let imageAttached = false;
    if (hasImage) {
      step = "attach-image";
      let fileInput = await page.$('input[type="file"][data-testid="fileInput"]');
      if (!fileInput) fileInput = await page.$('input[type="file"]');
      if (!fileInput) throw new Error("file input not found on compose page");
      await fileInput.setInputFiles(imagePaths.length > 1 ? imagePaths : imagePaths[0]);
      step = "wait-image-upload";

      // 2026-08-09 修正: 旧実装は role="progressbar" が 0 になるのを完了条件にしていたが、
      // これは X の「文字数カウンターの円形インジケータ」で常時 3 個存在する。
      // よって条件は永遠に成立せず、.catch() で握り潰されたままアップロード途中で送信され、
      // 画像が 1 枚も付かないまま投稿されていた (画像つき投稿がほぼ毎回これで失敗)。
      // 正しい完了サインは「添付プレビューの画像枚数」と「各画像の削除ボタン数」。
      const want = imagePaths.length;
      let attachedCount = 0;
      for (let i = 0; i < 45; i++) {
        attachedCount = await page.evaluate(() => {
          const box = document.querySelector('[data-testid="attachments"]');
          if (!box) return 0;
          const imgs = box.querySelectorAll("img").length;
          const removes = document.querySelectorAll('[aria-label*="削除"], [data-testid="removeMedia"]').length;
          // プレビューと削除ボタンが揃って初めて「その枚数はアップロード済み」と見なせる
          return Math.min(imgs, removes || imgs);
        });
        if (attachedCount >= want) break;
```

## 2. 開いているタブ（ホストと path の頭だけ）
```
タブ数 6
profile-picker/
x.com/heng_ji31590/status/212887112
x.com/heng_ji31590/verified_followe
x.com/heng_ji31590/followers
blank
x.com/heng_ji31590/verified_followe
```

## 3. compose を開いて入力欄を 20 秒測る
```
goto 完了 514ms ／ url=/compose/post
入力欄 20 秒で出ない
本文の頭: キーボードショートカットを表示するには、はてなマークを押してください キーボードショートカットを表示 / ホームタイムラインに移動 / トレンドに移動 / ホーム / 話題を検索 / 通知 / チャット / 通話 / Grok / サブスクリプション / 履歴 / クリエイタースタジオ / 記事 / プロフィール / もっと見る / ポスト / あんたバカぁ？まだ損してるの？速報💸 / @<伏せ> / ホーム / おすすめ / フォロー中 / NFL / NBA / 野球 /  /  / ポスト / ホームタイムライン / きつか🎹 / @<伏せ> / 5時間 / スマートグラスの温泉盗撮、正直もう防ぎようがないと思うよ /  / 学生にかけさせて撮らせる闇バイトも絶対流行るし、日本で規制しても海外からいくらでも入って
dialogs=1 textareas=0
```
何も入力していない。LLM 不使用・$0。
