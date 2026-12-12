# post-comment.js 全体（2026-12-12 20:13:54 JST・読むだけ）

```js
#!/usr/bin/env node
/* x352: X のアクションの間隔待ち（x-action-pacer）。空かなければ押さずに終わる */ { const _r=require("child_process").spawnSync(process.execPath,["/Users/ny/.openclaw/workspace/lib/x-action-pacer.cjs","
/**
 * post-comment.js v2 (2026-05-15: pinned-tweet ID bug 真の修正)
 * Capture CreateTweet GraphQL response for reliable tweet ID, scraping fallback.
 *
 * Args: <text-base64> <reply-target-url> [<image-paths-csv>]
 * Output: JSON {ok, reply_tweet_id?, url?, error?, step?, captured_via?}
 */
const { chromium } = require("playwright-core");

const CDP_URL = process.env.CHROME_CDP_URL || "http://127.0.0.1:18810";
const X_USERNAME = "heng_ji31590";

function out(obj) { console.log(JSON.stringify(obj)); }

// 2026-06-12: 文字化け投稿事故対策
const { decodeBase64Safe } = require("./lib/text-safety");

async function main() {
  const [textArg, targetUrl, imageArg] = process.argv.slice(2);
  if (!textArg || !targetUrl) { out({ ok: false, error: "args: <text-b64> <target-url>" }); process.exit(1); }
  const decoded = decodeBase64Safe(textArg);
  if (!decoded.ok) {
    out({ ok: false, step: "text-safety", error: "decode/validation failed", reason: decoded.reason, details: decoded.details });
    process.exit(1);
  }
  const text = decoded.text;

  let browser, page;
  const t0 = Date.now();
  let step = "connect";
    console.error("[step] " + step + " t=" + ((Date.now()-t0)|0) + "ms");
  try {
    browser = await chromium.connectOverCDP(CDP_URL, { timeout: 60000 });
    const ctx = browser.contexts()[0];
    page = await ctx.newPage();
    await page.addInitScript(() => { /* x654: 新しい投稿画面（testid なし）に旧 testid の目印を付ける */
      const __xtag = () => { try {
        const tag = (el, v) => { if (el && !el.getAttribute("data-testid")) el.setAttribute("data-testid", v); };
        const sync = (b) => { if (b) b.setAttribute("aria-disabled", (b.disabled || b.getAttribute("aria-disabled") === "true") ? "true" : "false"); };
        document.querySelectorAll('[role="dialog"] button').forEach((b) => { if ((b.innerText || "").trim() === "ポスト") { tag(b, "tweetButton"); sync(b); } });
        document.querySelectorAll('[role="dialog"] [data-slot="xds-modal-body"]').forEach((e) => tag(e, "attachments"));
        const ta = document.querySelector('textarea[aria-label^="返信をポスト"]');
        if (ta) { let a = ta; for (let k = 0; k < 8 && a; k++) { a = a.parentElement; const b = a && Array.from(a.querySelectorAll("button")).find((x) => (x.innerText || "").trim() === "返信"); if (b) { tag(b, "tweetButtonInline
      } catch (_) {} };
      setInterval(__xtag, 400);
    });

    step = "navigate-target";
    console.error("[step] " + step + " t=" + ((Date.now()-t0)|0) + "ms");
    await page.bringToFront().catch(()=>{});
    await page.goto(targetUrl, { waitUntil: "domcontentloaded", timeout: 20000 }).catch((e)=>{ console.error("[goto-err]", e.message.slice(0,80)); });
    // 2026-07-25: 3s → 6s + waitForLoadState 追加、 SPA 遅延吸収
    await page.waitForLoadState("domcontentloaded", { timeout: 5000 }).catch(()=>{});
    await page.waitForTimeout(6000);

    step = "find-reply-textarea";
    console.error("[step] " + step + " t=" + ((Date.now()-t0)|0) + "ms");
    // 2026-07-25 REVIVAL: 4日 comment 0件事故 → 選択子 4 個 順次 try、 失敗時 reply btn click fallback、 各段階 log
    // primary: tweetTextarea_0 (inline compose、 常時表示 bar)
    // fallback: role=textbox, aria-label 系
    const selectors = [
      'div[data-testid^="tweetTextarea_"][contenteditable="true"], [role="dialog"] textarea[aria-label^="いまどうしてる"], textarea[aria-label^="返信をポスト"]',
      'div[data-testid="tweetTextarea_0"]',
      'div[role="textbox"][contenteditable="true"][aria-label*="ポスト"]',
      'div[role="textbox"][contenteditable="true"]',
    ];
    let ta = null;
    for (const sel of selectors) {
      try {
        ta = await page.waitForSelector(sel, { timeout: 6000 });
        if (ta) { console.error("[textarea] found via primary sel: " + sel + " t=" + ((Date.now()-t0)|0) + "ms"); break; }
      } catch (_) {
        console.error("[textarea] not via: " + sel + " t=" + ((Date.now()-t0)|0) + "ms");
      }
    }
    if (!ta) {
      console.error("[textarea] primary all failed, trying reply btn click t=" + ((Date.now()-t0)|0) + "ms");
      const replyBtn = await page.$('[data-testid="reply"]').catch(()=>null);
      if (replyBtn) {
        await replyBtn.click().catch((e)=>{ console.error("[reply-click-err]", e.message.slice(0,60)); });
        await page.waitForTimeout(4000);
        for (const sel of selectors) {
          try {
            ta = await page.waitForSelector(sel, { timeout: 5000 });
            if (ta) { console.error("[textarea] found post-click via: " + sel + " t=" + ((Date.now()-t0)|0) + "ms"); break; }
          } catch (_) {}
        }
      } else {
        console.error("[textarea] no reply btn either t=" + ((Date.now()-t0)|0) + "ms");
      }
    }
    if (!ta) {
      // DOM snapshot for debug
      const dumpPath = "/tmp/post-comment-no-textarea-" + Date.now() + ".html";
      try {
        const html = await page.content();
        require("fs").writeFileSync(dumpPath, html);
        console.error("[textarea] DOM dumped: " + dumpPath);
      } catch (_) {}
      out({ ok: false, step, error: "no reply textarea", dump: dumpPath });
      process.exit(1);
    }

    step = "type-text";
    console.error("[step] " + step + " t=" + ((Date.now()-t0)|0) + "ms");
    // --- 2026-09-26 x154: 返信する相手の投稿に「いいね」も付ける ---
    // **おまけ。押せなくても返信は止めない。** 止めるのは x150 の 3 つのガードだけ。
    // REPLY_LIKE=off で無効にできる。すでに押してあるなら触らない（解除してしまう）
    if ((process.env.REPLY_LIKE || "on") !== "off") {
      try {
        const _x154art = /\/heng_ji31590\/status\//.test(String(targetUrl || "")) ? null : await page.$('article[data-testid="tweet"]'); // x551: 自分の投稿（スレッドの 2 投稿目）にはいいねしない
        if (!_x154art) {
          console.error("[x154] article が無い。いいねは飛ばす");
        } else if (await _x154art.$('[data-testid="unlike"]')) {
          console.error("[x154] すでに いいね済み。触らない");
        } else {
          const _x154btn = await _x154art.$('[data-testid="like"]');
          if (!_x154btn) {
            console.error("[x154] like ボタンが無い");
          } else {
            await _x154btn.click();
            // **押した結果を見る。** rc も「押せた」も証拠にならない（最上位ルール 13）
            // **page 側で待つ。** ElementHandle.waitForSelector は版で挙動が違う
            const _x154ok = await page.waitForSelector('article[data-testid="tweet"] [data-testid="unlike"]', { timeout: 6000 })
              .then(() => true).catch(() => false);
            console.error("[x154] like " + (_x154ok ? "付いた" : "**付いていない**"));
          }
        }
      } catch (e) {
        console.error("[x154] like で例外（返信は続ける）: " + String((e && e.message) || e).slice(0, 120));
      }
    }

    // --- 2026-09-26 x150: 打つ前に「どこに打つのか」を確かめる ---
    // 2026-09-25 に、返信のつもりが単独投稿になり、しかも先頭 2 文字が落ちた
    // （「アタシも…」→「シも…」）。原因は 2 つとも ここに在った。
    //   ① ページが目的の status から離れていても、そのまま打っていた
    //   ② click の後 400ms 待つだけで、フォーカスが載る前に delay:4 で打ち始めていた
    const _x150want = String(targetUrl || "").match(/status\/(\d+)/);
    if (_x150want && !page.url().includes(_x150want[1])) {
      out({ ok: false, step: "wrong-page", error: "返信先のページに居ない: url=" + page.url().slice(0, 120) });
      process.exit(1);
    }
    // x551: いいねなどで描き直されると先に掴んだ欄が外れる（2026-11-22 CAMP で 2 回）。クリックの直前に取り直す
    const _x551ta = (await page.$('div[data-testid^="tweetTextarea_"][contenteditable="true"], [role="dialog"] textarea[aria-label^="いまどうしてる"], textarea[aria-label^="返信をポスト"]')) || ta;
    await _x551ta.click();
    // **400ms の固定待ちをやめる。** カーソルが本当に載るまで待つ
    const _x150focus = await page.waitForFunction(() => {
      const a = document.activeElement;
      return !!a && a.getAttribute && a.getAttribute("contenteditable") === "true";
    }, { timeout: 8000 }).catch(() => null);
    if (!_x150focus) {
      out({ ok: false, step: "no-focus", error: "入力欄にフォーカスが載らない（打たずに止まる）" });
      process.exit(1);
    }
    // 2026-07-13 REWRITE: insertText は JS 直接注入で React onChange 発火せず → submit button disabled のまま
    //   → 実 typing (keyboard.type delay:4) で React state 更新 → tweetButtonInline enabled
    await page.keyboard.type(text, { delay: 4 });
    await page.waitForTimeout(1500);

    // 2026-09-23: **reply にも画像を付けられるようにした。**
    // run-publish.sh が chain[i].image_path を第 3 引数で渡してくる（i>=1 の reply）。
    // これが無かったため、スキーマに image_path? と書いてあっても
    // **エラーも出さずに画像だけ消えていた**（x134 のガードが投稿前に止めた）。
    const imagePaths = (imageArg && imageArg !== "null")
      ? imageArg.split(",").map((q) => q.trim()).filter(Boolean) : [];
    if (imagePaths.length) {
      step = "attach-image";
      console.error("[step] " + step + " n=" + imagePaths.length + " t=" + ((Date.now()-t0)|0) + "ms");
      if (imagePaths.length > 4) { out({ ok: false, step, error: "X allows max 4 images, got " + imagePaths.length }); process.exit(1); }
      const missing = imagePaths.filter((q) => !require("fs").existsSync(q));
      if (missing.length) { out({ ok: false, step, error: "image not found: " + missing.join(",") }); process.exit(1); }
      // post-via-playwright.js:44-47 と同じ取り方
      let fileInput = await page.$('input[type="file"][data-testid="fileInput"]');
      if (!fileInput) fileInput = await page.$('input[type="file"]');
      if (!fileInput) { out({ ok: false, step, error: "file input not found on reply composer" }); process.exit(1); }
      await fileInput.setInputFiles(imagePaths.length > 1 ? imagePaths : imagePaths[0]);
      // **付いたことを確かめてから送信する。** setInputFiles は投げるだけで待たない。
      // 確かめずに送ると**画像なしで出る**——防ぎたいのはまさにそれ
      const attached = await page.waitForSelector(
        '[data-testid="attachments"], [data-testid="media"] img, [data-testid="removeMedia"]',
        { timeout: 25000 }
      ).catch(() => null);
      if (!attached) { out({ ok: false, step, error: "attachment did not appear - 画像なしでは出さない" }); process.exit(1); }
      await page.waitForTimeout(1500);
    }

    // --- 2026-09-26 x150: 打った文字列と欄の中身が一致するかを見る ---
    // **一致しなければ送らない。** 先頭が落ちたまま出たのが、ここで止まる。
    // 厳しすぎて取りこぼすときは **投稿が減る側に外れる**（出てしまう側ではない）。
    // そのとき want_head / got_head が出るので、推測せずに緩められる。
    {
      const _got = await page.evaluate(() => {
        const t = document.querySelector('div[data-testid^="tweetTextarea_"][contenteditable="true"], [role="dialog"] textarea[aria-label^="いまどうしてる"], textarea[aria-label^="返信をポスト"]');
        return t ? (t.innerText || t.textContent || "") : "";
      });
      const _norm = (v) => String(v).replace(/\u200b/g, "").replace(/\s+$/g, "");
      // x247: X の入力欄は空行 1 つにつき改行を 1 つ多く返す（JAL [2/2] で 180 / 182・先頭は一致）。空白・改行は落として比べる
      const _x247sq = (v) => _norm(v).replace(/\s+/g, "");
      if (_x247sq(_got) !== _x247sq(text)) {
        out({
          ok: false, step: "text-mismatch",
          error: "欄の中身が打った文と違う。送らない",
          want_len: [..._norm(text)].length,
          got_len: [..._norm(_got)].length,
          want_head: _norm(text).slice(0, 12),
          got_head: _norm(_got).slice(0, 12),
        });
        process.exit(1);
      }
    }

    step = "arm-response-listener";
    console.error("[step] " + step + " t=" + ((Date.now()-t0)|0) + "ms");
    // 2026-05-15 v2: Listen for CreateTweet GraphQL response (most reliable tweet ID source)
    const responsePromise = page.waitForResponse(
      (resp) => /\/(CreateTweet|CreateNoteTweet|create_tweet)/i.test(resp.url()) && resp.request().method() === "POST",
      { timeout: 20000 }
    ).catch(() => null);

    step = "submit";
    console.error("[step] " + step + " t=" + ((Date.now()-t0)|0) + "ms");
    // 2026-07-13 REWRITE: button click 優先 (enabled 確認後)、 fallback で Meta+Enter
    const submitBtn = page.locator('[data-testid="tweetButtonInline"], [data-testid="tweetButton"]').first();
    let submitted = false;
    try {
      await submitBtn.waitFor({ timeout: 8000 });
      // Verify enabled — text がちゃんと React state に入ってれば aria-disabled=false
      const isDisabled = await submitBtn.evaluate(el => el.getAttribute("aria-disabled") === "true" || el.disabled).catch(() => false);
      if (!isDisabled) {
        await submitBtn.click({ timeout: 5000 });
        submitted = true;
      }
    } catch (_) {}
    // Fallback: keyboard shortcut (Meta+Enter or Ctrl+Enter)
    if (!submitted) {
      await ta.focus().catch(() => {});
      await page.waitForTimeout(200);
      await page.keyboard.press("Meta+Enter").catch(() => {});
      await page.waitForTimeout(500);
      await page.keyboard.press("Control+Enter").catch(() => {});
    }

    step = "wait-response-or-confirm";
    console.error("[step] " + step + " t=" + ((Date.now()-t0)|0) + "ms");
    const response = await responsePromise;
    let capturedTweetId = null;
    let capturedVia = null;
    if (response) {
      try {
        const json = await response.json();
        // X GraphQL has multiple shapes; cover the common ones
        capturedTweetId = json?.data?.create_tweet?.tweet_results?.result?.rest_id
                       || json?.data?.notetweet_create?.tweet_results?.result?.rest_id
                       || json?.data?.tweet?.rest_id
                       || null;
        if (capturedTweetId) capturedVia = "graphql_response";
      } catch (e) { /* ignore parse errors */ }
    }

    step = "wait-textarea-clear";
    console.error("[step] " + step + " t=" + ((Date.now()-t0)|0) + "ms");
    await page.waitForFunction(() => {
      const ta = document.querySelector('div[data-testid^="tweetTextarea_"][contenteditable="true"], [role="dialog"] textarea[aria-label^="いまどうしてる"], textarea[aria-label^="返信をポスト"]');
      return !ta || ta.textContent.trim() === "";
    }, { timeout: 15000 }).catch(() => null);
    await page.waitForTimeout(2000);

    // If GraphQL capture failed, fall back to scraping /with_replies (smarter than v1)
    if (!capturedTweetId) {
      step = "fallback-fetch-reply-id";
    console.error("[step] " + step + " t=" + ((Date.now()-t0)|0) + "ms");
      await page.goto(`https://x.com/${X_USERNAME}/with_replies`, { waitUntil: "domcontentloaded", timeout: 20000 }).catch(() => {});
      await page.waitForTimeout(4000);
      // Get the parent tweet ID we replied to (to exclude it)
      const parentMatch = targetUrl.match(/status\/(\d+)/);
      const parentId = parentMatch ? parentMatch[1] : null;

      // 2026-08-07 修正: 旧実装は「親以外で最初に見つかった自分の status」を無条件に採用していた。
      // 返信が実際には投稿されていなくても直近の別ツイート ID を掴んで ok:true を返すため、
      // スレッドの複数投稿が同じ ID になったり、誤爆に気付けなかった。本文一致を必須にする。
      const needle = text.replace(/\s+/g, "").slice(0, 18);
      capturedTweetId = await page.$$eval(
        'article',
        (articles, args) => {
          const { username, parentId, needle } = args;
          for (const article of articles) {
            // Skip pinned
            const sc = article.querySelector('[data-testid="socialContext"]');
            if (sc && /固定|Pinned/i.test(sc.textContent || "")) continue;
            const body = (article.innerText || "").replace(/\s+/g, "");
            if (needle && !body.includes(needle)) continue;   // 本文が違うものは採用しない
            // Collect ALL status links in this article, return the LAST own status that is NOT the parent
            const links = article.querySelectorAll('a[href*="/status/"]');
            const ownStatusIds = [];
            for (const a of links) {
              const m = a.getAttribute("href").match(new RegExp(`/${username}/status/(\\d+)`, "i"));
              if (m && m[1] !== parentId) ownStatusIds.push(m[1]);
            }
            if (ownStatusIds.length > 0) return ownStatusIds[0]; // first own (= the reply we just posted)
          }
          return null;
        },
        { username: X_USERNAME, parentId, needle }
      );
      if (capturedTweetId) capturedVia = "scrape_fallback_verified";
    }

    await page.close();
    await browser.close();

    if (!capturedTweetId) { out({ ok: false, step, error: "couldn't capture reply tweet id (graphql + scrape both failed)" }); process.exit(1); }

    // 2026-07-20 Layer 2: reply linkage post-verify
    // 独立 tweet 化 (X 側で 親 tweet と の 関係 保持失敗) を検知して 即削除
    step = "verify-reply-linkage";
    let linkageOK = false;
    try {
      const verifyPage = await browser.contexts()[0].newPage();
      await verifyPage.goto(`https://x.com/${X_USERNAME}/status/${capturedTweetId}`, { waitUntil: "domcontentloaded", timeout: 15000 }).catch(()=>{});
      await verifyPage.waitForTimeout(4000);
      const parentMatch = targetUrl.match(/status\/(\d+)/);
      const parentTweetId = parentMatch ? parentMatch[1] : null;
      linkageOK = await verifyPage.evaluate((args) => {
        const { parentId } = args;
        // 返信先 indicator: socialContext with "返信先" text, OR link to parent status ID
        const socialCtxs = document.querySelectorAll('[data-testid="socialContext"], [data-testid="reply-context"]');
        for (const el of socialCtxs) {
          if (/返信先|Replying to/i.test(el.textContent || "")) return true;
        }
        // Or: any link to the parent tweet
        if (parentId) {
          const links = document.querySelectorAll(`a[href*="/status/${parentId}"]`);
          if (links.length > 0) return true;
        }
        return false;
      }, { parentId: parentTweetId }).catch(()=>false);
      await verifyPage.close().catch(()=>{});
    } catch (e) { /* verify page error → treat as unknown, skip delete */ linkageOK = true; }

    if (!linkageOK) {
      // 独立 tweet 化検出 → 即削除
      try {
        const { execSync } = require("child_process");
        execSync(`ALLOW_DESTRUCTIVE=1 /usr/local/bin/node ${require("path").join(__dirname, "delete-tweet.js")} ${capturedTweetId} ${X_USERNAME}`, { timeout: 30000, stdio: "ignore" });
      } catch (e) { /* delete fail, still report linkage-lost */ }
      await page.close().catch(()=>{});
      await browser.close().catch(()=>{});
      out({ ok: false, step: "reply-linkage-lost", error: "posted but reply linkage lost, auto-deleted", tweet_id: capturedTweetId, target_url: targetUrl });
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
      reply_tweet_id: capturedTweetId,
      url: `https://x.com/${X_USERNAME}/status/${capturedTweetId}`,
      captured_via: capturedVia,
    });
  } catch (e) {
    if (page) try { await page.close(); } catch {}
    if (browser) try { await browser.close(); } catch {}
    out({ ok: false, step, error: e.message });
    process.exit(1);
  }
}

main();
```

## run-publish.sh で post-comment を呼ぶ行
```
2:# run-publish.sh (v3.2 2026-05-15: thread_chain サポート)
3:# 既存機能: text + image + thread_url_text の自動 reply
4:# 新規: kind=thread / thread_chain[] → main + 各 reply を順次投稿
7:#   - thread_chain[]: [{text, role: hook|link|body|cta, image_path?, url?}]
9:#   - 2個目以降 = reply chain (post-comment.js with previous tweet URL as target)
22:  thread_chain: e.thread_chain || null,
35:  process.stdout.write((o.thread_chain && Array.isArray(o.thread_chain) && o.thread_chain.length > 1) ? 'yes' : 'no');
78:# === Branch 1: thread_chain mode ===
80:  echo "[run-publish] thread_chain mode" >&2
87:const chain = o.thread_chain;
119:      if (!prevUrl) { console.log(JSON.stringify({ ok: false, step: 'thread-reply', error: 'no prev url for reply ' + i, thread_results: results })); return; }
122:      const cmd = \`/usr/local/bin/node scripts/post-comment.js \"\${textB64}\" \"\${prevUrl}\" \"\${imagePath}\"\`;
127:        results.push({ index: i, role: item.role || 'reply', ...r });
129:        else { console.log(JSON.stringify({ ok: false, step: 'thread-reply-' + i, error: r.error || 'reply ' + i + ' failed', thread_results: results })); return; }
131:        console.log(JSON.stringify({ ok: false, step: 'thread-reply-' + i + '-exec', error: e.message, child_stdout: String(e.stdout || '').slice(-700), child_stderr: String(e.stderr || '').slice(-700), thread_result
194:  THREAD_RES=$(/usr/local/bin/node scripts/post-comment.js "$THREAD_TEXT_B64" "$MAIN_URL" 2>"$ERR_TMP2")
197:  echo "[run-publish] thread reply: $THREAD_RES" >&2
```
