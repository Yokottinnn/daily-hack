# mutual-prune.js を読む（2026-12-07 00:37 JST・読むだけ・$0）

## 1. 大きさと関連のファイル
```
     340 /Users/ny/.openclaw/workspace/scripts/mutual-prune.js
     662 /Users/ny/.openclaw/workspace/scripts/follow-balance.js
    1002 total
3 Dec 5 23:41 follow-balance-notfollowing.json
8363 Dec 5 20:44 follow-balance-notfollowing.json.bak-x591
160 Jun 6 2026 following-snapshots
24485 Dec 6 18:34 mutual-prune-state.json
742 Jul 19 23:06 unfollow-whitelist.json
```

## 2. 『フォロー中のボタンが無い』の前後（mutual-prune.js・前 40 行〜後 20 行）
```
      reasons.push("格下 " + fc + " < min(" + Math.round(myFollowers * RATIO) + ", " + ABS_MIN + ")");
    }

    if (!reasons.length) { decided.push({ h, cut: false, why: "残す（" + fc + " フォロワー / " + idle + " 日前に投稿）" }); continue; }
    decided.push({ h, cut: true, why: reasons.join(" ＋ "), followers: fc, idle: idle });
  }

  const cuts = decided.filter((d) => d.cut);
  log("見たプロフィール: " + looked + " 件 / **外す候補: " + cuts.length + " 件**");
  for (const d of decided) {
    log("  " + (d.cut ? "✂ " : "・ ") + "@" + d.h + " — " + d.why);
  }

  if (DRY) {
    log("**DRY_RUN。1 件も外していない。**");
    await page.close();
    return;
  }

  let done = 0;
  for (const d of cuts.slice(0, MAXN)) {
    const h = d.h;
    try {
      await page.goto("https://x.com/" + h, { waitUntil: "domcontentloaded", timeout: 30000 });
      // x224: 空のページは開き直す（2026-10-03。空のページで「ボタンが無い」「フォロワー数が読めない」になっていた）
      { const ok = () => page.waitForSelector('[data-testid="UserName"], [data-testid="emptyState"]', { timeout: 15000 }).then(() => true).catch(() => false);
        if (!(await ok())) { log("  @" + h + ": ページが空。開き直す"); await page.reload({ waitUntil: "domcontentloaded", timeout: 30000 }).catch(() => {}); await ok(); } }
      await page.waitForTimeout(1500);
      const btn = await page.evaluate(() => {
        const bs = Array.from(document.querySelectorAll("button,[role=button]"));
        for (const b of bs) {
          const t = b.getAttribute("data-testid") || "";
          if (/-unfollow$|^unfollow/i.test(t)) return { testid: t, text: (b.innerText || "").trim() };
        }
        for (const b of bs) {
          const x = (b.innerText || "").trim();
          if (/^(フォロー中|Following)$/.test(x)) return { testid: b.getAttribute("data-testid") || "", text: x };
        }
        return null;
      });
      if (!btn) { log("  @" + h + ": フォロー中のボタンが無い（既に外れている可能性）"); continue; }
      if (!FOLLOWING_RE.test(btn.text) && !/-unfollow$|^unfollow/i.test(btn.testid)) {
        log("  @" + h + ": 「フォロー中」ではないので押さない: " + (btn.text || btn.testid));
        continue;
      }
      // x341（2026-10-25）: サブスクを出しているアカウントは「<id>-unfollow」が「購入する」ボタンで、押しても外れない。
      // 外すのはアイコンのボタン（aria「〇〇さんのフォローを解除」）→ 出るメニューの「〇〇さんのフォローを解除」。マウス操作で押す（JS の click() �
      // x419: フォロー解除は全ジョブ共有の台帳で 120 秒あけ・30 分 6 回まで（最上位ルール 23）。空くまで待って記録する。空かなければこの回はここまで
      { const _r = await require("/Users/ny/.openclaw/workspace/lib/x-action-pacer.cjs").waitTake("unfollow", 35 * 60 * 1000); if (!_r.ok) { console.log("  間隔待ちで空かない（" + _r.reason + "）。�
      if (await page.locator('[aria-label$="さんのフォローを解除"]').count()) {
        await page.locator('[aria-label$="さんのフォローを解除"]').first().click({ timeout: 8000 }).catch(() => {});
        await page.waitForTimeout(1200);
        await page.locator('[role="menuitem"]:has-text("さんのフォローを解除")').first().click({ timeout: 5000 }).catch(() => {});
      } else {
        await page.evaluate(() => {
          const bs = Array.from(document.querySelectorAll("button,[role=button]"));
          const t = bs.find((b) => /-unfollow$|^unfollow/i.test(b.getAttribute("data-testid") || "")) ||
                    bs.find((b) => /^(フォロー中|Following)$/.test((b.innerText || "").trim()));
          if (t) t.click();
        });
      }
```

## 3. 候補を集める部分（following の一覧をどこから取るか）
```
29:// 2026-10-12 x283: 未認証で釣り合いが悪い相互を外す（相手のフォロー中÷フォロワー がこれ以上）。未設定なら効かない
36:const FOLLOWING_RE = /^(フォロー中|Following)$/;
74:async function scrapeList(page, url, want) {
76:  await page.goto(url, { waitUntil: "domcontentloaded", timeout: 40000 });
101:  await page.goto("https://x.com/" + handle, { waitUntil: "domcontentloaded", timeout: 30000 });
111:    // x283: フォロー中の数も読む
112:    const fw = document.querySelector('a[href$="/following"]');
113:    res.followingText = fw ? (fw.innerText || "").trim() : null;
140:    await page.goto("https://x.com/home", { waitUntil: "domcontentloaded", timeout: 30000 });
158:  const following = await scrapeList(page, "https://x.com/" + me + "/following", 400);
159:  log("フォロー中: " + following.size + " 件");
160:  if (following.size === 0) { log("**0 件しか読めない。ページが壊れている。何もしない。**"); await page.close(); return; }
162:  const followers = await scrapeList(page, "https://x.com/" + me + "/followers", 600);
183:  const mutual = [...following].filter((h) => lowerFollowers.has(h.toLowerCase()));
217:    // x283: 未認証（認証済みは上で残している）で、相手のフォロー中÷フォロワー が RATIO_CUT 以上
218:    if (RATIO_CUT !== null && fc > 0) { const fwc = parseCount(p.followingText); if (fwc !== null && fwc / fc >= RATIO_CUT) reasons.push("釣り合い " + (fwc / fc).toFixed(2) + "（" + fwc + "/"
243:      await page.goto("https://x.com/" + h, { waitUntil: "domcontentloaded", timeout: 30000 });
256:          if (/^(フォロー中|Following)$/.test(x)) return { testid: b.getAttribute("data-testid") || "", text: x };
260:      if (!btn) { log("  @" + h + ": フォロー中のボタンが無い（既に外れている可能性）"); continue; }
262:        log("  @" + h + ": 「フォロー中」ではないので押さない: " + (btn.text || btn.testid));
277:                    bs.find((b) => /^(フォロー中|Following)$/.test((b.innerText || "").trim()));
309:  // 印を付けないと外したのに「フォロー中」と誤認される。
321:        if (e2.unfollowed_at && e2.still_following === false) continue;
322:        e2.still_following = false;
```

## 4. follow-balance.js が x591 で足した『開き直してもう一度待つ』部分（比べる用）
```
      for (let w = 0; w < 12; w++) {
        btn = await findBtn();
        if (btn) break;
        await page.waitForTimeout(900);
      }
      // x591: 一度で「無い」と決めない。開き直して、もう一度だけ待つ（x590: 『フォローしていない』と覚えた人は、開き直すと実際はフォロー中だった）
      if (!btn) {
        await page.reload({ waitUntil: "domcontentloaded", timeout: 30000 }).catch(() => {});
        await page.waitForTimeout(3000);
        for (let w = 0; w < 15; w++) {
          btn = await findBtn();
          if (btn) break;
          await page.waitForTimeout(1000);
        }
      }
      if (!btn) {
        // **「無い」と決める前に、なぜ無いのかを出す。**
        // 凍結・削除・鍵・そもそも読み込めていない、を区別できないと直せない
        const why = await page.evaluate(() => {
          const t = (document.body && document.body.innerText || "").slice(0, 400);
          const seen = Array.from(document.querySelectorAll("button,[role=button]"))
            .map((b) => (b.getAttribute("data-testid") || "?") + ":" + (b.innerText || "").trim().slice(0, 10))
            .filter((x) => /follow/i.test(x)).slice(0, 4).join(" | ");
          return {
            path: location.pathname,
            suspended: /凍結|suspended/i.test(t),
            notfound: /存在しません|doesn.t exist|Account not found/i.test(t),
            locked: /鍵アカウント|protected|posts are protected/i.test(t),
            empty: t.length < 40,
            follow_btns: seen || "(無し)",
          };
        }).catch(() => null);
        // **`-follow`（＝「フォロー」）しか無いなら、そもそもフォローしていない。**
        // 一覧の取り込み間違い。**押す対象ではないので、そう書く。**
        const notFollowing = !!(why && !why.suspended && !why.notfound && !why.locked &&
                                !why.empty && /-follow:/.test(String(why.follow_btns || "")) &&
                                !/-unfollow:/.test(String(why.follow_btns || "")));
        if (notFollowing) {
          notF++;
          notFollowSet.add(String(h).toLowerCase());
          try {
            fs.writeFileSync(NOTFOLLOW, JSON.stringify([...notFollowSet].sort(), null, 2));
            JSON.parse(fs.readFileSync(NOTFOLLOW, "utf8"));   // **書いた JSON を読み直す**
          } catch (e) { log("  （覚えられない: " + String(e.message).slice(0, 60) + "）"); }
          log("  @" + h + ": **フォローしていない**（一覧の取り込み間違い。押さない・覚えた）");
        } else {
          if (why && why.empty) { try { let j = {}; try { j = JSON.parse(fs.readFileSync(require("path").join(process.env.HOME, ".openclaw/workspace/data/follow-balance-empty.json"), "utf8")); } catch (e) {} co
          log("  @" + h + ": フォロー中のボタンが無い" +
              (why ? " — " + JSON.stringify(why) : "（理由も取れない）"));
        }
        continue;
```
