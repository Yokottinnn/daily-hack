# 投稿画面の作り（2026-12-21 00:39:12 JST・読むだけ）

## post-via-playwright.js の目印付け（47〜66 行）
```
    if (contexts.length === 0) { out({ ok: false, step, error: "no contexts" }); process.exit(1); }
    context = contexts[0];
    page = await context.newPage();
    await page.addInitScript(() => { /* x654: 新しい投稿画面（testid なし）に旧 testid の目印を付ける */
      const __xtag = () => { try {
        const tag = (el, v) => { if (el && !el.getAttribute("data-testid")) el.setAttribute("data-testid", v); };
        const sync = (b) => { if (b) b.setAttribute("aria-disabled", b.disabled ? "true" : "false"); };
        document.querySelectorAll('[role="dialog"] button').forEach((b) => { if ((b.innerText || "").trim() === "ポスト") { tag(b, "tweetButton"); sync(b); } });
        document.querySelectorAll('[role="dialog"] [data-slot="xds-modal-body"]').forEach((e) => tag(e, "attachments"));
        const ta = document.querySelector('textarea[aria-label^="返信をポスト"]');
        if (ta) { let a = ta; for (let k = 0; k < 8 && a; k++) { a = a.parentElement; const b = a && Array.from(a.querySelectorAll("button")).find((x) => (x.innerText || "").trim() === "返信"); if (b) { tag(b, "tweetBu
      } catch (_) {} };
      setInterval(__xtag, 400);
    });
    // 2026-05-31 fix: dialog 自動 dismiss (notification permission 等で Playwright が死ぬ問題回避)
    page.on("dialog", d => { d.dismiss().catch(() => {}); });

    step = "navigate-compose";
    await page.goto(COMPOSE_URL, { waitUntil: "domcontentloaded", timeout: 30000 });

    step = "wait-textarea";
    // 2026-07-06: X UI render 遅延で 20s timeout 発生 → 5s pre-wait + 30s に緩和 (post-comment.js と同様)
    await page.waitForTimeout(5000);
    const textareaSelector = 'div[data-testid^="tweetTextarea_"][contenteditable="true"], [role="dialog"] textarea[aria-label^="いまどうしてる"], textarea[aria-label^="返信をポスト"]';
    await page.waitForSelector(textareaSelector, { timeout: 30000 });
```

## 投稿画面の要素（入力欄・ボタンの属性だけ。本文なし）
```
url https://x.com/compose/post
{"tag":"button","role":"button","data-testid":"GrokDrawerHeader","aria-label":"Grok","type":"button"}
{"tag":"button","role":"button","data-testid":"chat-drawer-main","aria-label":"チャット","type":"button"}
{"tag":"button","role":"button","data-testid":"app-bar-close","aria-label":"閉じる","type":"button"}
{"tag":"div","data-testid":"tweetTextarea_0_label"}
{"tag":"div","data-testid":"tweetTextarea_0RichTextInputContainer"}
{"tag":"div","role":"textbox","contenteditable":"true","data-testid":"tweetTextarea_0","aria-label":"ポスト本文"}
{"tag":"button","role":"button","aria-label":"全員が返信できます","type":"button"}
{"tag":"button","role":"button","aria-label":"前","type":"button"}
{"tag":"button","role":"button","aria-label":"画像や動画を追加","type":"button"}
{"tag":"input","data-testid":"fileInput","type":"file"}
{"tag":"button","role":"button","data-testid":"gifSearchButton","aria-label":"GIF画像を追加","type":"button"}
{"tag":"button","role":"button","data-testid":"grokImgGen","aria-label":"画像を生成","type":"button"}
{"tag":"button","role":"button","data-testid":"createPollButton","aria-label":"投票を追加","type":"button"}
{"tag":"button","role":"button","aria-label":"絵文字を追加","type":"button"}
{"tag":"button","role":"button","data-testid":"scheduleOption","aria-label":"ポストを予約","type":"button"}
{"tag":"button","role":"button","data-testid":"geoButton","aria-label":"位置情報を追加","type":"button"}
{"tag":"button","role":"button","data-testid":"contentDisclosureButton","aria-label":"コンテンツ開示","type":"button"}
{"tag":"button","role":"button","aria-label":"次へ","type":"button"}
{"tag":"button","role":"button","data-testid":"tweetButton","type":"button"}
{"tag":"button","role":"button","aria-label":"ホームタイムラインに移動","type":"button"}
{"tag":"button","role":"button","aria-label":"トレンドに移動","type":"button"}
{"tag":"button","role":"button","data-testid":"AppTabBar_More_Menu","aria-label":"その他のメニュー項目","type":"button"}
{"tag":"a","role":"link","data-testid":"SideNav_NewTweet_Button","aria-label":"ポストする"}
{"tag":"button","role":"button","data-testid":"SideNav_AccountSwitcher_Button","aria-label":"アカウントメニュー","type":"button"}
{"tag":"button","role":"button","aria-label":"タイムラインを管理","type":"button"}
{"tag":"button","role":"button","aria-label":"新しいポストがあります。新しいポストに移動するには、ピリオドキーを押してください。","type":"button"}
{"tag":"button","role":"button","data-testid":"tweetButtonInline","type":"button"}
{"tag":"article","role":"article","data-testid":"tweet"}
{"tag":"div","data-testid":"Tweet-User-Avatar"}
{"tag":"button","role":"button","data-testid":"caret","aria-label":"もっと見る","type":"button"}
{"tag":"div","data-testid":"tweetText"}
{"tag":"button","role":"button","data-testid":"reply","aria-label":"0 件の返信。返信する","type":"button"}
{"tag":"button","role":"button","data-testid":"retweet","aria-label":"25 件のリポスト件。リポスト","type":"button"}
{"tag":"button","role":"button","data-testid":"like","aria-label":"82 件のいいね。いいねする","type":"button"}
{"tag":"button","role":"button","aria-label":"Grokのアクション","type":"button"}
{"tag":"button","role":"button","data-testid":"bookmark","aria-label":"ブックマーク","type":"button"}
{"tag":"button","role":"button","aria-label":"ポストを共有","type":"button"}
{"tag":"button","role":"button","data-testid":"retweet","aria-label":"4 件のリポスト件。リポスト","type":"button"}
{"tag":"button","role":"button","data-testid":"like","aria-label":"42 件のいいね。いいねする","type":"button"}
{"tag":"button","role":"button","data-testid":"tweet-text-show-more-link","type":"button"}
{"tag":"div","data-testid":"tweetPhoto"}
{"tag":"button","role":"button","aria-label":"動画を再生. 長さ:   19 秒","type":"button"}
{"tag":"button","role":"button","data-testid":"reply","aria-label":"1 件の返信。返信する","type":"button"}
{"tag":"button","role":"button","data-testid":"retweet","aria-label":"22 件のリポスト件。リポスト","type":"button"}
{"tag":"button","role":"button","data-testid":"like","aria-label":"99 件のいいね。いいねする","type":"button"}
{"tag":"button","role":"button","data-testid":"reply","aria-label":"2 件の返信。返信する","type":"button"}
{"tag":"button","role":"button","data-testid":"retweet","aria-label":"33 件のリポスト件。リポスト","type":"button"}
{"tag":"button","role":"button","data-testid":"like","aria-label":"564 件のいいね。いいねする","type":"button"}
{"tag":"button","role":"button","aria-label":"Close","type":"button"}
{"tag":"button","role":"button","data-testid":"2057304262095605761-follow","aria-label":"フォロー @kumo_room01","type":"button"}
{"tag":"button","role":"button","data-testid":"1129375137923395584-follow","aria-label":"フォロー @BigboyT2y","type":"button"}
{"tag":"button","role":"button","data-testid":"2031301941838725120-follow","aria-label":"フォロー @hide_libra_fd","type":"button"}
{"tag":"button","role":"button","aria-label":"もっと見る","type":"button"}
```
