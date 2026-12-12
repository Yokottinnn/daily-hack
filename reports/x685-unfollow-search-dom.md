# 解除と候補探しの画面（2026-12-12 23:14:51 JST・読むだけ）

## follow-balance のソース（解除まわり）
```
8://   - アンフォローは data-testid の *-unfollow を押し、確認ダイアログを確定する
72:  for (const p of ["data/mutual-prune-whitelist.json", "data/unfollow-whitelist.json", "data/whitelist.json"]) {
129:  await page.goto(url, { waitUntil: "domcontentloaded", timeout: 40000 });
144:      // x587: おすすめ（まだフォローしていない人）が一覧に混ざる。フォロー中ボタン（-unfollow）がある欄だけ拾う。ボタンが 1 つも読めなければ従来どおり全部拾う
146:      const withBtn = cellsAll.filter((c) => c.querySelector('[data-testid$="-follow"],[data-testid$="-unfollow"]'));
148:      const cellsUse = useF ? cellsAll.filter((c) => c.querySelector('[data-testid$="-unfollow"]')) : cellsAll;
186:  await page.goto("https://x.com/" + handle, { waitUntil: "domcontentloaded", timeout: 12000 });
217:    await page.goto("https://x.com/home", { waitUntil: "domcontentloaded", timeout: 30000 });
219:    { const ok = () => page.waitForSelector('[data-testid=AppTabBar_Profile_Link]', { timeout: 15000 }).then(() => true).catch(() => false);
285:  // x411: ページが空で押せなかった相手を、7 日以内に 2 回なら今回は見ない（枠を空振りで使わない）
286:  { let n = 0; try { const j = JSON.parse(fs.readFileSync(require("path").join(process.env.HOME, ".openclaw/workspace/data/follow-balance-empty.json"), "utf8")); const lim = Date.now() - 7 * 86400000; for (const [k, ts] of Object.entries(j)) { if ((ts || [
316:    await page.goto("https://x.com/" + me, { waitUntil: "domcontentloaded", timeout: 30000 });
432:      if (!v || typeof v !== "object" || v.followback_status !== "no" || v.unfollowed_at || !v.scheduled_unfollow_at) continue;
433:      if (new Date(v.scheduled_unfollow_at).getTime() < now) x227Due.add(String(k).replace(/^@/, "").toLowerCase());
514:      await page.goto("https://x.com/" + h, { waitUntil: "domcontentloaded", timeout: 30000 });
516:      const x219Ready = () => page.waitForSelector('[data-testid="UserName"], [data-testid="emptyState"]', { timeout: 15000 }).then(() => true).catch(() => false);
518:        log("  @" + h + ": ページが空。開き直す");
527:          if (/-unfollow$|^unfollow/i.test(t)) return { testid: t, text: (b.innerText || "").trim() };
575:                                !/-unfollow:/.test(String(why.follow_btns || "")));
591:      if (!FOLLOWING_RE.test(btn.text) && !/-unfollow$|^unfollow/i.test(btn.testid)) {
595:      // x341（2026-10-25）: サブスクを出しているアカウントは「<id>-unfollow」が「購入する」ボタンで、押しても外れない。
598:      { const _r = await require("/Users/ny/.openclaw/workspace/lib/x-action-pacer.cjs").waitTake("unfollow", 35 * 60 * 1000); if (!_r.ok) { log("  間隔待ちで空かない（" + _r.reason + "）。この回はここまで（x403）"); break; } }
606:          const t = bs.find((b) => /-unfollow$|^unfollow/i.test(b.getAttribute("data-testid") || "")) ||
613:        const c2 = document.querySelector("[data-testid=confirmationSheetConfirm]");
626:        state[h] = { unfollowed_at: new Date().toISOString(), why: c.why, rank: c.rank };
630:        log("  @" + h + ": 押したが外れていない（" + after + "）");
647:        rf[k].unfollowed_at = new Date().toISOString(); rf[k].unfollow_source = "follow-balance"; rf[k].unfollow_reason = u.why; wrote++;
```

## comment-warmup が候補を探す場所
```
asuka-gen.js.bak.20260712-comment-variety-off
comment-orchestrator.sh
comment-orchestrator.sh.bak-20260913-204446
comment-orchestrator.sh.bak-20260913-210115
comment-orchestrator.sh.bak.20260510-180212
comment-orchestrator.sh.bak.20260511-172448
comment-orchestrator.sh.bak.20260513-followE
comment-orchestrator.sh.bak.20260518-auto-reply
comment-orchestrator.sh.bak.20260606-eplan-revive
comment-orchestrator.sh.bak.20260705-approval-required
```

## 実画面の読み取り
```
選んだハンドル: /Eduard8AJr
### プロフィール
{
 "url": "/Eduard8AJr",
 "title": "マンガ大好き（@<伏せ>） / X",
 "articles": 6,
 "tweetTid": 6,
 "mainText": "マンガ大好き 1,682件のポスト マンガ大好き @<伏せ> オススメの漫画紹介しています ※許可をいただいて掲載、紹介しています。PR digitalcommerce.co.jp 2011年10月からXを利用しています 851 �
 "btn": [
  {
   "al": "",
   "tx": "ホームタイムラインに移動",
   "tid": null,
   "act": null
  },
  {
   "al": "",
   "tx": "トレンドに移動",
   "tid": null,
   "act": null
  },
  {
   "al": "その他のメニュー項目",
   "tx": "もっと見る",
   "tid": null,
   "act": null
  },
  {
   "al": "アカウントメニュー",
   "tx": "あんたバカぁ？まだ損してるの？速報💸 @<伏せ>",
   "tid": null,
   "act": null
  },
  {
   "al": "戻る",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "認証済みアカウント",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "Grok",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "検索",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "もっと見る",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "ポスト通知をオンにする",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "認証済みアカウント",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "メッセージ",
   "tx": "メッセージ",
   "tid": null,
   "act": null
  },
  {
   "al": "@<伏せ>さんのフォローを解除",
   "tx": "フォロー中",
   "tid": null,
   "act": null
  },
  {
   "al": "",
   "tx": "ポスト",
   "tid": null,
   "act": null
  },
  {
   "al": "",
   "tx": "メディア",
   "tid": null,
   "act": null
  },
  {
   "al": "認証済みアカウント",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "このポストを説明する",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "もっと見る",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "3件の返信。返信する\n",
   "tx": "3",
   "tid": "reply",
   "act": null
  },
  {
   "al": "4件の件のリポスト。リポストする",
   "tx": "4",
   "tid": "retweet",
   "act": null
  },
  {
   "al": "35件のいいね。いいねする\n",
   "tx": "35",
   "tid": "like",
   "act": null
  },
  {
   "al": "ブックマーク",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "共有",
   "tx": "",
   "tid": null,
   "act": "share"
  },
  {
   "al": "認証済みアカウント",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "このポストを説明する",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "もっと見る",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "1件の返信。返信する\n",
   "tx": "1",
   "tid": "reply",
   "act": null
  },
  {
   "al": "0件の件のリポスト。リポストする",
   "tx": "",
   "tid": "retweet",
   "act": null
  },
  {
   "al": "17件のいいね。いいねする\n",
   "tx": "17",
   "tid": "like",
   "act": null
  },
  {
   "al": "ブックマーク",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "共有",
   "tx": "",
   "tid": null,
   "act": "share"
  },
  {
   "al": "認証済みアカウント",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "このポストを説明する",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "もっと見る",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "0件の返信。返信する\n",
   "tx": "",
   "tid": "reply",
   "act": null
  },
  {
   "al": "0件の件のリポスト。リポストする",
   "tx": "",
   "tid": "retweet",
   "act": null
  },
  {
   "al": "7件のいいね。いいねする\n",
   "tx": "7",
   "tid": "like",
   "act": null
  },
  {
   "al": "ブックマーク",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "共有",
   "tx": "",
   "tid": null,
   "act": "share"
  },
  {
   "al": "認証済みアカウント",
   "tx": "",
   "tid": null,
   "act": null
  }
 ]
}
フォロー中ボタンを押した: true
### 確認ダイアログ
{
 "html": "<div data-open=\"\" id=\"_R_16j55cpe9kp2ql56_\" role=\"dialog\" tabindex=\"-1\" data-base-ui-focusable=\"\" data-slot=\"xds-modal-surface\" class=\"pointer-events-auto group/xds-modal-surface relative flex min-h-0 w-full max-w-full flex-col outline-h
 "btn": [
  {
   "tx": "キャンセル",
   "al": null,
   "tid": "confirmationSheetCancel"
  },
  {
   "tx": "フォロー解除",
   "al": null,
   "tid": "confirmationSheetConfirm"
  },
  {
   "tx": "",
   "al": null,
   "tid": null
  }
 ]
}
### 検索（新しい順）
{
 "url": "/search",
 "title": "ポイ活 - 検索 / X",
 "articles": 9,
 "tweetTid": 9,
 "mainText": "ポイ活 - 検索 話題のポスト 最新 アカウント メディア リスト タイムラインを検索 しゅうず芋@<伏せ>月はゴスペラーズ坂ツアーUNIVER5OUL 鈴鹿･名古屋･大阪 @<伏せ> 28秒 わーい、勝っ�
 "btn": [
  {
   "al": "",
   "tx": "ホームタイムラインに移動",
   "tid": null,
   "act": null
  },
  {
   "al": "",
   "tx": "トレンドに移動",
   "tid": null,
   "act": null
  },
  {
   "al": "その他のメニュー項目",
   "tx": "もっと見る",
   "tid": null,
   "act": null
  },
  {
   "al": "アカウントメニュー",
   "tx": "あんたバカぁ？まだ損してるの？速報💸 @<伏せ>",
   "tid": null,
   "act": null
  },
  {
   "al": "戻る",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "もっと見る",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "このポストを説明する",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "もっと見る",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "0件の返信。返信する\n",
   "tx": "",
   "tid": "reply",
   "act": null
  },
  {
   "al": "0件の件のリポスト。リポストする",
   "tx": "",
   "tid": "retweet",
   "act": null
  },
  {
   "al": "0件のいいね。いいねする\n",
   "tx": "",
   "tid": "like",
   "act": null
  },
  {
   "al": "ブックマーク",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "共有",
   "tx": "",
   "tid": null,
   "act": "share"
  },
  {
   "al": "このポストを説明する",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "もっと見る",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "0件の返信。返信する\n",
   "tx": "",
   "tid": "reply",
   "act": null
  },
  {
   "al": "0件の件のリポスト。リポストする",
   "tx": "",
   "tid": "retweet",
   "act": null
  },
  {
   "al": "0件のいいね。いいねする\n",
   "tx": "",
   "tid": "like",
   "act": null
  },
  {
   "al": "ブックマーク",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "共有",
   "tx": "",
   "tid": null,
   "act": "share"
  },
  {
   "al": "このポストを説明する",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "もっと見る",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "0件の返信。返信する\n",
   "tx": "",
   "tid": "reply",
   "act": null
  },
  {
   "al": "0件の件のリポスト。リポストする",
   "tx": "",
   "tid": "retweet",
   "act": null
  },
  {
   "al": "0件のいいね。いいねする\n",
   "tx": "",
   "tid": "like",
   "act": null
  },
  {
   "al": "ブックマーク",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "共有",
   "tx": "",
   "tid": null,
   "act": "share"
  },
  {
   "al": "このポストを説明する",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "もっと見る",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "メディアを表示",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "再生",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "再生",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "0件の返信。返信する\n",
   "tx": "",
   "tid": "reply",
   "act": null
  },
  {
   "al": "0件の件のリポスト。リポストする",
   "tx": "",
   "tid": "retweet",
   "act": null
  },
  {
   "al": "0件のいいね。いいねする\n",
   "tx": "",
   "tid": "like",
   "act": null
  },
  {
   "al": "ブックマーク",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "共有",
   "tx": "",
   "tid": null,
   "act": "share"
  },
  {
   "al": "認証済みアカウント",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "このポストを説明する",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "もっと見る",
   "tx": "",
   "tid": null,
   "act": null
  }
 ]
}
### ホーム
{
 "url": "/home",
 "title": "ホーム / X",
 "articles": 9,
 "tweetTid": 9,
 "mainText": "ホーム おすすめ フォロー中 NFL NBA 野球 ポスト ホームタイムライン ハル＠働くうさぎ @<伏せ> 45分 みなさま 明日もお休みですね🐰 ゆっくり眠って、おやすみなさい AIで生成 13 4 18 15
 "btn": [
  {
   "al": "",
   "tx": "ホームタイムラインに移動",
   "tid": null,
   "act": null
  },
  {
   "al": "",
   "tx": "トレンドに移動",
   "tid": null,
   "act": null
  },
  {
   "al": "その他のメニュー項目",
   "tx": "もっと見る",
   "tid": null,
   "act": null
  },
  {
   "al": "アカウントメニュー",
   "tx": "あんたバカぁ？まだ損してるの？速報💸 @<伏せ>",
   "tid": null,
   "act": null
  },
  {
   "al": "アカウントメニュー",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "",
   "tx": "おすすめ",
   "tid": null,
   "act": null
  },
  {
   "al": "",
   "tx": "フォロー中",
   "tid": null,
   "act": null
  },
  {
   "al": "",
   "tx": "NFL",
   "tid": null,
   "act": null
  },
  {
   "al": "",
   "tx": "NBA",
   "tid": null,
   "act": null
  },
  {
   "al": "",
   "tx": "野球",
   "tid": null,
   "act": null
  },
  {
   "al": "タイムラインを管理",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "もっと見る",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "メディアを追加",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "もっと見る",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "GIF画像を追加",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "もっと見る",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "画像を生成",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "もっと見る",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "絵文字を追加",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "もっと見る",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "ポストを引用",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "もっと見る",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "投票を追加",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "もっと見る",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "ポストを予約",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "もっと見る",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "コンテンツ開示",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "もっと見る",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "位置情報を追加",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "返信できるアカウント: 全員",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "",
   "tx": "ポスト",
   "tid": null,
   "act": null
  },
  {
   "al": "認証済みアカウント",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "このポストを説明する",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "もっと見る",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "13件の返信。返信する\n",
   "tx": "13",
   "tid": "reply",
   "act": null
  },
  {
   "al": "4件の件のリポスト。リポストする",
   "tx": "4",
   "tid": "retweet",
   "act": null
  },
  {
   "al": "18件のいいね。いいねする\n",
   "tx": "18",
   "tid": "like",
   "act": null
  },
  {
   "al": "ブックマーク",
   "tx": "",
   "tid": null,
   "act": null
  },
  {
   "al": "共有",
   "tx": "",
   "tid": null,
   "act": "share"
  },
  {
   "al": "認証済みアカウント",
   "tx": "",
   "tid": null,
   "act": null
  }
 ]
}
```
