# 投稿画面が開かない原因（2026-12-11 22:12:05 JST・読むだけ・$0）

## 1. post-via-playwright.js の先頭
```js
47:    // 2026-05-31 fix: dialog 自動 dismiss (notification permission 等で Playwright が死ぬ問題回避)
48:    page.on("dialog", d => { d.dismiss().catch(() => {}); });
50:    step = "navigate-compose";
51:    await page.goto(COMPOSE_URL, { waitUntil: "domcontentloaded", timeout: 30000 });
53:    step = "wait-textarea";
120:            const srcs = await page.$$eval('[role="dialog"] img', (xs) => xs.filter((x) => x.offsetWidth > 120 && x.offsetHeight > 120).map((x) => x.getAttribute("src") || ""));
126:            const nx = page.locator('[role="dialog"]:has([data-testid="endEditingButton"]) [aria-label="次の画像"]:not([aria-disabled="true"])').last();
132:            const dbg = await page.$$eval('[role="dialog"] img', (xs) => xs.map((x) => (x.getAttribute("src") || "").slice(0, 60) + " " + x.offsetWidth + "x" + x.offsetHeight));
133:            throw new Error("編集画面で " + (i + 1) + " 枚目を特定できない（at=" + at + "） thumbs=" + JSON.stringify(thumbs.map((t) => t.slice(0, 60))) + " dialog_imgs=" + JSON.stringify(dbg));
135:          let box = page.locator('[role="dialog"] textarea').first();
137:            await page.locator('[role="dialog"] a[aria-label="画像の説明を編集"]').first().click().catch(() => {});
139:            box = page.locator('[role="dialog"] textarea').first();
146:          const save = page.locator('[role="dialog"] [data-testid="endEditingButton"]').first();
212:    step = "wait-textarea-clear";
226:      await page.goto(TIMELINE_URL, { waitUntil: "domcontentloaded", timeout: 30000 });
```

## 2. 開いているタブ（ホストと path の頭だけ）
```
タブ数 7
profile-picker/
media-console.a8.net/program/list/partnered
x.com/heng_ji31590/verified_followe
x.com/heng_ji31590/followers
blank
x.com/heng_ji31590/verified_followe
x.com/heng_ji31590/verified_followe
```

## 3. compose を開いて入力欄を 20 秒測る
```
goto 完了 503ms ／ url=/compose/post
入力欄 20 秒で出ない
本文の頭: キーボードショートカットを表示するには、はてなマークを押してください キーボードショートカットを表示 / ホームタイムラインに移動 / トレンドに移動 / ホーム / 話題を検索 / 通知 / チャット / 通話 / Grok / サブスクリプション / 履歴 / クリエイタースタジオ / 記事 / プロフィール / もっと見る / ポスト / あんたバカぁ？まだ損してるの？速報💸 / @<伏せ> / ホーム / おすすめ / フォロー中 / NFL / NBA / 野球 /  /  / ポスト / ホームタイムライン / ドミンゴ / @<伏せ> / 3時間 / 上田綺世って世界のセンターフォワードの中でどの辺に位置するんだろう。 /  / 【別格】 / ・ケイン / ・エンバペ / ・ハーランド /  / 【S】 / ・ラフィーニャ / ・ジョ
ダイアログ: [{"t":"ポストを作成\n下書き\n\n\nポスト","ids":"","btn":"下書き|ポスト"}]
dialogs=1 textareas=0
```
何も入力していない。LLM 不使用・$0。
