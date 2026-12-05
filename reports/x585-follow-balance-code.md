# follow-balance.js の候補の作り方（2026-12-05 21:03 JST・読むだけ・$0）

## 行数と更新日時
```
     646 /Users/ny/.openclaw/workspace/scripts/follow-balance.js
-rw-r--r--  1 ny  staff  40926 Nov  3 21:29 ~/.openclaw/workspace/scripts/follow-balance.js
```

## 『一覧の取り込み間違い』の前後（番号つき）
```
486:   }
487:   if (typeof x408Skip !== "undefined") log("認証済みと記録で分かっていて開かなかった相互: " + x408Skip + " 件（x408）");
488:   log("プロフィールを開いた: " + reads + " 件 / **外す候補 合計 " + cuts.length + " 件**" +
489:       (timeUp ? "（**" + DECIDE_BUDGET_S + " 秒 で打ち切った。相互を見切れていない**）" : ""));
490:   log("守った内訳: ホワイトリスト " + kept["ホワイトリスト"] + " / 反応をくれた人 " + kept["反応をくれた人"] + " / 猶予 " + kept["猶予"]);
491:   for (const c of cuts) log("  ✂ @" + c.h + " — " + c.why);
492: 
493:   if (DRY) {
494:     log("**DRY_RUN。1 件も外していない。**");
495:     await page.close();
496:     process.exit(0);
497:     return;
498:   }
499: 
500:   let state = {};
501:   try { state = JSON.parse(fs.readFileSync(STATE, "utf8")); } catch (e) {}
502:   let done = 0;
503:   let notF = 0;   // **一覧に混ざっていた「そもそもフォローしていない」人の数**
504:   for (const c of cuts) {
505:     if (done >= quota) { log("外れた数が上限 " + quota + " 件に届いた。残りの候補は次回（x411）"); break; }
506:     const h = c.h;
507:     try {
508:       await page.goto("https://x.com/" + h, { waitUntil: "domcontentloaded", timeout: 30000 });
509:       // x219: 空のページは開き直す（2026-10-03。下調べで続けて開いたあと、本文が空のページが返り 0 件になっていた）
510:       const x219Ready = () => page.waitForSelector('[data-testid="UserName"], [data-testid="emptyState"]', { timeout: 15000 }).then(() => true).catch(() => false);
511:       if (!(await x219Ready())) {
512:         log("  @" + h + ": ページが空。開き直す");
513:         await page.reload({ waitUntil: "domcontentloaded", timeout: 30000 }).catch(() => {});
514:         await x219Ready();
515:       }
516:       await page.waitForTimeout(1500);
517:       const findBtn = () => page.evaluate(() => {
518:         const bs = Array.from(document.querySelectorAll("button,[role=button]"));
519:         for (const b of bs) {
520:           const t = b.getAttribute("data-testid") || "";
521:           if (/-unfollow$|^unfollow/i.test(t)) return { testid: t, text: (b.innerText || "").trim() };
522:         }
523:         for (const b of bs) {
524:           const x = (b.innerText || "").trim();
525:           if (/^(フォロー中|Following)$/.test(x)) return { testid: b.getAttribute("data-testid") || "", text: x };
526:         }
527:         return null;
528:       });
529:       // **固定待ちで 1 回 見るだけだと、描画前に「無い」と判定する。**
530:       // 2026-09-27 の本番初回で、8 件 中 4 件 が **約 4 秒** で「ボタンが無い」になった
531:       // （外れた 2 件 は 7〜10 秒 かかっている）。**出るまで待つ。**
532:       let btn = null;
533:       for (let w = 0; w < 12; w++) {
534:         btn = await findBtn();
535:         if (btn) break;
536:         await page.waitForTimeout(900);
537:       }
538:       if (!btn) {
539:         // **「無い」と決める前に、なぜ無いのかを出す。**
540:         // 凍結・削除・鍵・そもそも読み込めていない、を区別できないと直せない
541:         const why = await page.evaluate(() => {
542:           const t = (document.body && document.body.innerText || "").slice(0, 400);
543:           const seen = Array.from(document.querySelectorAll("button,[role=button]"))
544:             .map((b) => (b.getAttribute("data-testid") || "?") + ":" + (b.innerText || "").trim().slice(0, 10))
545:             .filter((x) => /follow/i.test(x)).slice(0, 4).join(" | ");
546:           return {
547:             path: location.pathname,
548:             suspended: /凍結|suspended/i.test(t),
549:             notfound: /存在しません|doesn.t exist|Account not found/i.test(t),
550:             locked: /鍵アカウント|protected|posts are protected/i.test(t),
551:             empty: t.length < 40,
552:             follow_btns: seen || "(無し)",
553:           };
554:         }).catch(() => null);
555:         // **`-follow`（＝「フォロー」）しか無いなら、そもそもフォローしていない。**
556:         // 一覧の取り込み間違い。**押す対象ではないので、そう書く。**
557:         const notFollowing = !!(why && !why.suspended && !why.notfound && !why.locked &&
558:                                 !why.empty && /-follow:/.test(String(why.follow_btns || "")) &&
559:                                 !/-unfollow:/.test(String(why.follow_btns || "")));
560:         if (notFollowing) {
561:           notF++;
562:           notFollowSet.add(String(h).toLowerCase());
563:           try {
564:             fs.writeFileSync(NOTFOLLOW, JSON.stringify([...notFollowSet].sort(), null, 2));
565:             JSON.parse(fs.readFileSync(NOTFOLLOW, "utf8"));   // **書いた JSON を読み直す**
566:           } catch (e) { log("  （覚えられない: " + String(e.message).slice(0, 60) + "）"); }
567:           log("  @" + h + ": **フォローしていない**（一覧の取り込み間違い。押さない・覚えた）");
568:         } else {
569:           if (why && why.empty) { try { let j = {}; try { j = JSON.parse(fs.readFileSync(require("path").join(process.env.HOME, ".openclaw/workspace/data/follow-balance-empty.json"), "utf8")); } catch (e) {} const k = String(h).toLower
570:           log("  @" + h + ": フォロー中のボタンが無い" +
571:               (why ? " — " + JSON.stringify(why) : "（理由も取れない）"));
572:         }
573:         continue;
574:       }
575:       if (!FOLLOWING_RE.test(btn.text) && !/-unfollow$|^unfollow/i.test(btn.testid)) {
576:         log("  @" + h + ": 「フォロー中」ではないので押さない: " + (btn.text || btn.testid));
577:         continue;
578:       }
579:       // x341（2026-10-25）: サブスクを出しているアカウントは「<id>-unfollow」が「購入する」ボタンで、押しても外れない。
580:       // 外すのはアイコンのボタン（aria「〇〇さんのフォローを解除」）→ 出るメニューの「〇〇さんのフォローを解除」。マウス操作で押す（JS の click() では開かない）
581:       // x403: フォロー解除は全ジョブ共有の台帳で 120 秒あけ・30 分 6 回まで（最上位ルール 23）。空くまで待って記録する。空かなければこの回はここまで
```

## 一覧（following / followers）を集める部分
```
243:    following = await scrapeList(page, "https://x.com/" + me + "/following", 800);
262:    if (MODE === "collect") {
326:        following: toN(pick('a[href$="/following"]')),
```

## 集める関数の本体（最初に出た function collect* から 60 行）
```
見つからない
```

## 一覧のキャッシュの形（件数だけ・名前は出さない）
```
at 2026-12-05T11:39:03.600Z me （名前あり）
following 684 件（配列）
followers 852 件（配列）
following のうち followers にも居る数: 567
notfollowing 件数: 496
notfollowing のうち following 一覧に居る数: 164
```
