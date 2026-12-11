# 投稿画面が開かない原因（2026-12-11 22:27:17 JST・読むだけ・$0）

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
goto 完了 453ms ／ url=/compose/post
入力欄 20 秒で出ない
本文の頭: キーボードショートカットを表示するには、はてなマークを押してください キーボードショートカットを表示 / ホームタイムラインに移動 / トレンドに移動 / ホーム / 話題を検索 / 通知 / チャット / 通話 / Grok / サブスクリプション / 履歴 / クリエイタースタジオ / 記事 / プロフィール / もっと見る / ポスト / あんたバカぁ？まだ損してるの？速報💸 / @<伏せ> / ホーム / おすすめ / フォロー中 / NFL / NBA / 野球 /  /  / ポスト / ホームタイムライン / ひろ｜初心者ブロガー🔰 / @<伏せ> / 27分 / 金曜日みなさんお疲れ様ですー！ /  / フォロワー4,500人を突破致しましたー！🎉 /  / 5,000人、ハーフ万垢までもう少しです！！ /  / ち
編集欄候補: [{"tag":"TEXTAREA","ce":null,"role":null,"tid":null,"aria":"いまどうしてる?","vis":true,"cls":"m-0 box-border border-0 p-0 font-inherit leading-inherit tra"},{"tag":"TEXTAREA","ce":null,"role":null,"tid":null,"aria":"いまどうしてる?","vis":true,"cls":"m-0 box-border border-0 p-0 font-inherit leading-inherit tra"}]
ダイアログ内 testid: 
ダイアログ HTML 頭: <div data-open="" id="_R_6kp2ql56_" role="dialog" tabindex="-1" data-base-ui-focusable="" style="--nested-dialogs: 0; --x-modal-header-h: 60px;" data-slot="xds-modal-surface" data-composer="v1" data-modal-slot-surface="" class="pointer-events-auto group/xds-modal-surface relative flex min-h-0 w-full max-w-full flex-col outline-hidden [contain:layout_paint] [&amp;_[data-xds-modal-riding]]:relative [&amp;_[data-xds-modal-riding]]:bottom-auto bg-modal [--x-modal-bg:var(--x-bg-modal)] shadow-lg transition-[opacity,scale,translate] duration-200 sm:duration-150 sm:ease-out sm:data-ending-style:duration-100 sm:data-ending-style:ease-in [--x-modal-pad:--spacing(6)] sm:max-w-(--x-modal-width) sm:rounded-lg sm:data-[starting-style]:scale-97 sm:data-[starting-style]:opacity-0 sm:data-[ending-style]:scale-98 sm:data-[ending-style]:opacity-0 sm:[--x-modal-width:600px] max-sm:flex-1 max-sm:[contain:size_layout_paint] max-sm:rounded-none max-sm:[--x-modal-pad:--spacing(4)] max-sm:[--x-modal-bg:var(--x-bg-primary)] max-sm:bg-primary max-sm:shadow-none max-sm:data-[starting-style]:translate-y-full max-sm:data-[ending-style]:translate-y-full ring-[0.5px] ring-(color:--x-border-normal) sm:mt-[max(0px,calc((100cqh-var(--x-modal-max-h,640px))/2))] sm:max-h-[min(var(--x-modal-max-h,640px),100%)] max-sm:ring-0" aria-labelledby="base-ui-_R_2mdjnukp2ql56_"><div data-slot="xds-modal-scroller" tabindex="-1" class="x-scroll-fade-source relative flex min-h-0 grow origin-top flex-col overflow-y-auto overscroll-none outline-hidden scroll-pt-(--x-modal-header-h) scroll-pb-(--x-modal-footer-h) has-[[data-slot=xds-modal-header]:focus-within]:scroll-pt-0 has-[[data-slot=xds-modal-footer]:focus-within]:scroll-pb-0 data-xds-modal-shrinking:overflow-visible after:pointer-events-none after:sticky after:botto
8 秒後 tweetTextarea の数: 0
dialogs=1 textareas=0
```
何も入力していない。LLM 不使用・$0。
