# 投稿画面が開かない原因（2026-12-11 22:42:26 JST・読むだけ・$0）

## 1. post-via-playwright.js の先頭
```js
     282 /Users/ny/.openclaw/workspace/scripts/post-via-playwright.js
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
        await page.waitForTimeout(2000);
      }
      if (attachedCount < want) {
        await page.close(); await browser.close();
        out({ ok: false, step, error: "画像のアップロードが完了しないため投稿を中止しました",
              images_expected: want, images_attached: attachedCount });
        process.exit(1);
      }
      console.error(`[post-via-playwright] attached ${attachedCount}/${want} image(s)`);
      await page.waitForTimeout(1500);
      imageAttached = true;

      // 2026-10-11 x264: 画像の説明（ALT）。ALT_TEXTS_FILE（JSON 配列）があれば、i 枚目に alts[i] を入れる（空ならその画像は飛ばす）。
      // CC BY / CC BY-SA の撮影者名を ALT に書く運用（CLAUDE.md 最上位ルール 8）。**入れられなければ投稿しない**（throw → 投稿ボタンを押さない）。
      // 画面の作りは x263 で実物を読んだ: 添付ごとの [data-testid="altTextWrapper"] → 編集画面の textarea → [data-testid="endEditingButton"]
      if (process.env.ALT_TEXTS_FILE) {
        step = "alt-text";
        const alts = JSON.parse(fs.readFileSync(process.env.ALT_TEXTS_FILE, "utf8"));
        for (let i = 0; i < alts.length; i++) {
          if (!alts[i]) continue;
          // 2026-10-11 x265: 複数枚を添付すると altTextWrapper は 1 個にまとまる（x264 で実測）。
          // そのときは押して編集画面を開き「次の画像」で i 枚目まで送る（2026-11-05 x425: 「次へ」は編集画面ではいつも押せず、2 枚目以降で必ず落ちていた・x424）。**送った先が i 枚目かを画
          const thumbs = await page.$$eval('[data-testid="attachments"] img', (xs) => xs.map((x) => x.getAttribute("src") || ""));
          const wrappers = page.locator('[data-testid="attachments"] [data-testid="altTextWrapper"]');
          const n = await wrappers.count();
          if (n === 0) throw new Error("altTextWrapper が無い");
          await wrappers.nth(n > i ? i : 0).click();
          await page.waitForTimeout(2500);
          const curIndex = async () => {
            const srcs = await page.$$eval('[role="dialog"] img', (xs) => xs.filter((x) => x.offsetWidth > 120 && x.offsetHeight > 120).map((x) => x.getAttribute("src") || ""));
            for (const sv of srcs) { const k = thumbs.indexOf(sv); if (k >= 0) return k; }
            return -1;
          };
          let at = await curIndex();
          for (let guard = 0; at !== i && guard < 12; guard++) { // x554: 4 回では 6 枚目以降に届かない（2026-11-24 クリスマスマーケットで止まった）
            const nx = page.locator('[role="dialog"]:has([data-testid="endEditingButton"]) [aria-label="次の画像"]:not([aria-disabled="true"])').last();
            if (!(await nx.count())) break;
            await nx.click(); await page.waitForTimeout(1500);
            at = await curIndex();
          }
          if (at !== i) {
            const dbg = await page.$$eval('[role="dialog"] img', (xs) => xs.map((x) => (x.getAttribute("src") || "").slice(0, 60) + " " + x.offsetWidth + "x" + x.offsetHeight));
            throw new Error("編集画面で " + (i + 1) + " 枚目を特定できない（at=" + at + "） thumbs=" + JSON.stringify(thumbs.map((t) => t.slice(0, 60))) + " dialog_imgs=" + JSON.stringify(dbg));
          }
          let box = page.locator('[role="dialog"] textarea').first();
          if (!(await box.count())) {
            await page.locator('[role="dialog"] a[aria-label="画像の説明を編集"]').first().click().catch(() => {});
            await page.waitForTimeout(1500);
            box = page.locator('[role="dialog"] textarea').first();
          }
          if (!(await box.count())) throw new Error("ALT の入力欄が見つからない（" + (i + 1) + " 枚目）");
          await box.fill(alts[i]);
          await page.waitForTimeout(500);
          const got = await box.inputValue();
          if (got.replace(/\s/g, "") !== String(alts[i]).replace(/\s/g, "")) throw new Error("ALT が入りきらない（" + (i + 1) + " 枚目） got_len=" + got.length + " want_len=" + alts[i].length);
          const save = page.locator('[role="dialog"] [data-testid="endEditingButton"]').first();
          if (!(await save.count())) throw new Error("ALT の保存ボタンが無い");
          await save.click();
          await page.waitForTimeout(1500);
          console.error("[post-via-playwright] alt set for image " + (i + 1) + " (" + got.length + " chars)");
        }
      }
    }

    // 2026-05-15 v3: arm GraphQL response listener BEFORE submit
    step = "arm-response-listener";
    const responsePromise = page.waitForResponse(
      (resp) => /\/(CreateTweet|CreateNoteTweet|create_tweet)/i.test(resp.url()) && resp.request().method() === "POST",
      { timeout: 30000 }
    ).catch(() => null);

    // 2026-08-07: 送信は Meta+Enter だが、X 側が投稿を受け付けない状態
    // (文字数超過・画像処理中など) だとボタンが aria-disabled のままで、キーを押しても
    // 何も起きない。従来はそれを検知せず後段の fallback が別ツイートの ID を拾って
    // 成功扱いにしていた。押す前に必ず投稿可能かを確認する。
    // x570: 画像の処理中はボタンが押せない。押せるようになるまで最大 30 秒待つ（2026-12-03 新豊洲で止まった）
    for (let w570 = 0; w570 < 30; w570++) { const dis = await page.evaluate(() => { const b = document.querySelector('[data-testid="tweetButton"]') || document.querySelector('[data-testid="tweetButtonInline"]'); return !b || b.getAttribute("aria-disabled") ===
    step = "verify-submittable";
    const submittable = await page.evaluate(() => {
      const btn = document.querySelector('[data-testid="tweetButton"]')
               || document.querySelector('[data-testid="tweetButtonInline"]');
      if (!btn) return { ok: false, reason: "post_button_not_found" };
      if (btn.getAttribute("aria-disabled") === "true") return { ok: false, reason: "post_button_disabled" };
      return { ok: true };
    });
    if (!submittable.ok) {
      try { await page.screenshot({ path: (process.env.HOME || "/tmp") + "/.openclaw/workspace/logs/post-disabled-last.png" }); } catch (_) {} // x570
      await page.close(); await browser.close();
      out({ ok: false, step, error: "X refused to enable the post button — nothing was posted",
            reason: submittable.reason, weighted_length: weightedLength(text), image_attached: imageAttached });
      process.exit(1);
    }

    step = "submit-via-keyboard";
    // 2026-08-09: 画像を添付するとコンポーザーが再描画され、最初に取得した
    // ElementHandle が DOM から外れる ("Element is not attached to the DOM")。
    // 画像つき投稿が毎回ここで落ちていたので、送信直前に取り直す。
    await page.locator(textareaSelector).first().click({ timeout: 10000 }).catch(async () => {
      await page.locator(textareaSelector).first().focus().catch(() => {});
    });
    await page.waitForTimeout(300);
    // x369: 2026-10-28 ごろから Meta+Enter で送れなくなった。投稿ボタンをクリックし、押せなければ近道で送る
    { const b=page.locator('[data-testid="tweetButton"], [data-testid="tweetButtonInline"]').first(); let done=false;
      try { if (!(await b.evaluate(el=>el.getAttribute("aria-disabled")==="true"||el.disabled))) { await b.click({ timeout: 5000 }); done=true; } } catch (_) {}
      if (!done) await page.keyboard.press("Meta+Enter"); }

    step = "wait-response-or-confirm";
    const response = await responsePromise;
    let capturedTweetId = null;
    let capturedVia = null;
    if (response) {
      try {
        const json = await response.json();
        capturedTweetId = json?.data?.create_tweet?.tweet_results?.result?.rest_id
                       || json?.data?.notetweet_create?.tweet_results?.result?.rest_id
                       || json?.data?.tweet?.rest_id
                       || null;
        if (capturedTweetId) capturedVia = "graphql_response";
      } catch (e) { /* ignore */ }
    }

    step = "wait-textarea-clear";
    await page.waitForFunction(() => {
      const ta = document.querySelector('div[data-testid^="tweetTextarea_"][contenteditable="true"]');
      return !ta || ta.textContent.trim() === "";
    }, { timeout: 15000 }).catch(() => null);
    await page.waitForTimeout(2500);

    // Fallback: scrape /username with pinned skip
    // 2026-08-07 修正: 旧実装は「タイムライン先頭の非固定ツイート」を無条件に採用していた。
    // そのため投稿が失敗していても直近の無関係なツイート ID を掴んで ok:true を返し、
    // 呼び出し側 (run-publish.sh) がその URL を親として後続の返信をぶら下げ、
    // 他人のツイート配下へ誤爆した。本文の一致を必ず確認してから採用する。
    if (!capturedTweetId) {
      step = "fallback-scrape";
      await page.goto(TIMELINE_URL, { waitUntil: "domcontentloaded", timeout: 30000 });
      await page.waitForTimeout(2500);
      // 記号や空白の差で外さないよう、本文先頭を正規化した部分列で突き合わせる
      const needle = text.replace(/\s+/g, "").slice(0, 18);
      const tweetUrl = await page.$$eval(
        'article',
        (articles, args) => {
          const { username, needle } = args;
          for (const article of articles) {
            const socialContext = article.querySelector('[data-testid="socialContext"]');
            if (socialContext && /固定|Pinned/i.test(socialContext.textContent || "")) continue;
            const body = (article.innerText || "").replace(/\s+/g, "");
            if (needle && !body.includes(needle)) continue;   // 本文が一致しないものは採用しない
            const links = article.querySelectorAll('a[href*="/status/"]');
            for (const a of links) {
              const m = a.getAttribute("href").match(new RegExp(`/${username}/status/(\\d+)`, "i"));
              if (m) return m[1];
            }
          }
          return null;
        },
        { username: X_PROFILE_USERNAME, needle }
      );
      if (tweetUrl) { capturedTweetId = tweetUrl; capturedVia = "scrape_fallback_verified"; }
    }

    await page.close();
    await browser.close();

    if (!capturedTweetId) {
      out({ ok: false, step, error: "tweet posted but couldn't capture tweet ID (graphql + scrape both failed)", image_attached: imageAttached });
      process.exit(1);
    }
    // 2026-06-12: 投稿成功後 30s 内に文字化け watchdog を背景 spawn
    try {
      const { spawn } = require("child_process");
      const watchdog = spawn("/usr/local/bin/node", [require("path").join(__dirname, "post-publish-watchdog.js"), capturedTweetId], {
        detached: true, stdio: "ignore", env: process.env,
      });
      watchdog.unref();
    } catch (e) { /* watchdog spawn failure must not break main return */ }
    out({
      ok: true,
      tweet_id: capturedTweetId,
      url: `https://x.com/${X_PROFILE_USERNAME}/status/${capturedTweetId}`,
      image_attached: imageAttached,
      captured_via: capturedVia,
    });
  } catch (err) {
    if (page) try { await page.close(); } catch {}
    if (browser) try { await browser.close(); } catch {}
    out({ ok: false, step, error: err.message });
    process.exit(1);
  }
}

main();
```

## 2. 開いているタブ（ホストと path の頭だけ）
```
タブ数 8
profile-picker/
accounts.google.com/signin/oauth/id
media-console.a8.net/program/list/partnered
x.com/heng_ji31590/verified_followe
x.com/heng_ji31590/followers
blank
x.com/heng_ji31590/verified_followe
x.com/heng_ji31590/verified_followe
```

## 3. compose を開いて入力欄を 20 秒測る
```
goto 完了 454ms ／ url=/compose/post
入力欄 20 秒で出ない
本文の頭: キーボードショートカットを表示するには、はてなマークを押してください キーボードショートカットを表示 / ホームタイムラインに移動 / トレンドに移動 / ホーム / 話題を検索 / 通知 / チャット / 通話 / Grok / サブスクリプション / 履歴 / クリエイタースタジオ / 記事 / プロフィール / もっと見る / ポスト / あんたバカぁ？まだ損してるの？速報💸 / @<伏せ> / ホーム / おすすめ / フォロー中 / NFL / NBA / 野球 /  /  / ポスト / ホームタイムライン / 旅するジロー / @<伏せ> / 28分 / うどん県 / 名店中の名店 /  / 山越うどん / かまたま大 /  / ぷるんぷるん喉越し٩( ᐛ )و / いつまでも /  / #うどん県 #山越うどん / 00:09 / 旅するジ
textarea: [{"aria":"いまどうしてる?","name":"","ph":"いまどうしてる?","vis":true}]
file input: [{"accept":".jpg,.jpeg,.png,.webp,.gif,.mp4,.mov,image/jpeg,image/png,im","multiple":true,"tid":null,"aria":null},{"accept":".jpg,.jpeg,.png,.webp,.gif,.mp4,.mov,image/jpeg,image/png,im","multiple":true,"tid":null,"aria":null}]
ボタン: [{"t":"","aria":"閉じる","tid":null,"dis":null},{"t":"下書き","aria":"","tid":null,"dis":null},{"t":"","aria":"もっと見る","tid":null,"dis":null},{"t":"","aria":"メディアを追加","tid":null,"dis":null},{"t":"","aria":"もっと見る","tid":null,"dis":null},{"t":"","aria":"GIF画像を追加","tid":null,"dis":null},{"t":"","aria":"もっと見る","tid":null,"dis":null},{"t":"","aria":"画像を生成","tid":null,"dis":null},{"t":"","aria":"もっと見る","tid":null,"dis":null},{"t":"","aria":"絵文字を追加","tid":null,"dis":null},{"t":"","aria":"もっと見る","tid":null,"dis":null},{"t":"","aria":"ポストを引用","tid":null,"dis":null},{"t":"","aria":"もっと見る","tid":null,"dis":null},{"t":"","aria":"投票を追加","tid":null,"dis":null},{"t":"","aria":"もっと見る","tid":null,"dis":null},{"t":"","aria":"ポストを予約","tid":null,"dis":null},{"t":"","aria":"もっと見る","tid":null,"dis":null},{"t":"","aria":"コンテンツ開示","tid":null,"dis":null},{"t":"","aria":"もっと見る","tid":null,"dis":null},{"t":"","aria":"位置情報を追加","tid":null,"dis":null},{"t":"","aria":"返信できるアカウント: 全員","tid":null,"dis":null},{"t":"ポスト","aria":"","tid":null,"dis":true},{"t":"","aria":"","tid":null,"dis":null}]
testid（関係しそうなもの）: 
dialogs=1 textareas=0
```
何も入力していない。LLM 不使用・$0。
