# 返信スクリプトの旧 selector（2026-12-11 23:14:27 JST・読むだけ・$0）

## 1. post-comment.js の旧 testid の行
```
50:    // primary: tweetTextarea_0 (inline compose、 常時表示 bar)
53:      'div[data-testid^="tweetTextarea_"][contenteditable="true"]',
54:      'div[data-testid="tweetTextarea_0"]',
69:      const replyBtn = await page.$('[data-testid="reply"]').catch(()=>null);
136:    const _x551ta = (await page.$('div[data-testid^="tweetTextarea_"][contenteditable="true"]')) || ta;
148:    //   → 実 typing (keyboard.type delay:4) で React state 更新 → tweetButtonInline enabled
172:        '[data-testid="attachments"], [data-testid="media"] img, [data-testid="removeMedia"]',
185:        const t = document.querySelector('div[data-testid^="tweetTextarea_"][contenteditable="true"]');
215:    const submitBtn = page.locator('[data-testid="tweetButtonInline"], [data-testid="tweetButton"]').first();
255:      const ta = document.querySelector('div[data-testid^="tweetTextarea_"][contenteditable="true"]');
     366 /Users/ny/.openclaw/workspace/scripts/post-comment.js
```

## 2. 旧 tweetTextarea_ / tweetButton を使うスクリプト（件数）
```
8 post-comment.js
6 post-via-playwright.js
5 post-quote-tweet.js
3 post-qt-v2.js
3 compose-page-test.js
2 test-image-upload.js
2 qt-probe.js
2 post-qt-manual.js
2 post-pinned-tweet.js
```
