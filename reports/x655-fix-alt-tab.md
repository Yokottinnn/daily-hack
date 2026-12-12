# ALT のタブを先に押す（2026-12-12 14:30:54 JST）

```
タブ押しを追加
構文 OK
```

## post-comment.js のページ作り
```
35:    browser = await chromium.connectOverCDP(CDP_URL, { timeout: 60000 });
37:    page = await ctx.newPage();
42:    await page.goto(targetUrl, { waitUntil: "domcontentloaded", timeout: 20000 }).catch((e)=>{ console.error("[goto-err]", e.message.slice(0,80)); });
264:      await page.goto(`https://x.com/${X_USERNAME}/with_replies`, { waitUntil: "domcontentloaded", timeout: 20000 }).catch(() => {});
310:      const verifyPage = await browser.contexts()[0].newPage();
311:      await verifyPage.goto(`https://x.com/${X_USERNAME}/status/${capturedTweetId}`, { waitUntil: "domcontentloaded", timeout: 15000 }).catch(()=>{});
```

## DRYRUN（2 枚＋ALT・投稿しない）
```
[post-via-playwright] attached 2/2 image(s)
[post-via-playwright] alt set for image 1 (18 chars)
[post-via-playwright] alt set for image 2 (18 chars)
{"ok":false,"step":"verify-submittable","error":"X refused to enable the post button — nothing was posted","reason":"post_button_disabled","weighted_length":12,"image_attached":true}
```
投稿していない（X_DRYRUN）。LLM 不使用・$0。
