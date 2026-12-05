# 解除まわりの設定（2026-12-05 23:50 JST・読むだけ・$0）

## plist: ai.openclaw.follow-balance（環境変数と起動時刻）
```
{
  "EnvironmentVariables" => {
    "DECIDE_BUDGET_S" => "300"
    "FOLLOW_RATIO_GLIDE" => "500:0.62,700:0.60,1000:0.55,1500:0.50"
    "GRACE_DAYS" => "3"
    "HOME" => "~"
    "LIST_BUDGET_S" => "110"
    "MAX_PROFILE_READS" => "60"
    "MAX_UNFOLLOW" => "20"
    "MIN_UNFOLLOW" => "2"
    "PATH" => "/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
  }
  "Label" => "ai.openclaw.follow-balance"
  "ProgramArguments" => [
    0 => "/bin/bash"
    1 => "~/.openclaw/workspace/lib/x-jitter.sh"
    2 => "1500"
    3 => "/usr/local/bin/node"
    4 => "~/.openclaw/workspace/scripts/follow-balance.js"
  ]
  "RunAtLoad" => false
  "StandardErrorPath" => "~/.openclaw/workspace/logs/follow-balance.log"
  "StandardOutPath" => "~/.openclaw/workspace/logs/follow-balance.log"
  "StartCalendarInterval" => [
    0 => {
      "Hour" => 11
      "Minute" => 45
    }
    1 => {
      "Hour" => 20
      "Minute" => 15
    }
    2 => {
      "Hour" => 15
      "Minute" => 15
    }
  ]
  "WorkingDirectory" => "~/.openclaw/workspace"
}
```

## plist: ai.openclaw.mutual-prune（環境変数と起動時刻）
```
{
  "EnvironmentVariables" => {
    "ABS_MIN" => "300"
    "CDP_URL" => "http://127.0.0.1:18810"
    "GRACE_DAYS" => "3"
    "HOME" => "~"
    "INACTIVE_DAYS" => "30"
    "MAX_UNFOLLOW" => "8"
    "MUTUAL_RATIO_CUT" => "0.8"
    "OPS_WS" => "~/.openclaw/workspace"
    "PATH" => "/usr/local/bin:/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin"
    "RATIO" => "0.20"
  }
  "Label" => "ai.openclaw.mutual-prune"
  "ProgramArguments" => [
    0 => "/bin/bash"
    1 => "~/.openclaw/workspace/lib/x-jitter.sh"
    2 => "1500"
    3 => "/usr/local/bin/node"
    4 => "~/.openclaw/workspace/scripts/mutual-prune.js"
  ]
  "RunAtLoad" => false
  "StandardErrorPath" => "~/.openclaw/workspace/logs/mutual-prune.err"
  "StandardOutPath" => "~/.openclaw/workspace/logs/mutual-prune.out"
  "StartCalendarInterval" => [
    0 => {
      "Hour" => 6
      "Minute" => 0
    }
    1 => {
      "Hour" => 18
      "Minute" => 0
    }
    2 => {
      "Hour" => 12
      "Minute" => 30
    }
  ]
  "WorkingDirectory" => "~/.openclaw/workspace"
}
```

## plist: ai.openclaw.badge-followback（環境変数と起動時刻）
```
{
  "EnvironmentVariables" => {
    "FOLLOWBACK_MAX_PER_RUN" => "25"
  }
  "Label" => "ai.openclaw.badge-followback"
  "ProgramArguments" => [
    0 => "/bin/bash"
    1 => "~/.openclaw/workspace/lib/x-jitter.sh"
    2 => "1500"
    3 => "/bin/bash"
    4 => "-lc"
    5 => "~/.openclaw/workspace/scripts/run-badge-followback.sh >> ~/.openclaw/workspace/logs/badge-followback.log 2>&1"
  ]
  "StandardErrorPath" => "~/.openclaw/workspace/logs/badge-followback.stderr.log"
  "StandardOutPath" => "~/.openclaw/workspace/logs/badge-followback.stdout.log"
  "StartCalendarInterval" => [
    0 => {
      "Hour" => 21
      "Minute" => 50
    }
    1 => {
      "Hour" => 8
      "Minute" => 50
    }
    2 => {
      "Hour" => 16
      "Minute" => 20
    }
  ]
}
```

## follow-balance.js: 1 回の上限（quota）と目標比率の計算（330〜440 行）
```
330:       };
331:       return {
332:         following: toN(pick('a[href$="/following"]')),
333:         followers: toN(pick('a[href$="/verified_followers"]') || pick('a[href$="/followers"]')),
334:       };
335:     });
336:   } catch (e) { hdr = null; }
337: 
338:   let quota = Math.min(MAXN, Math.max(MINN, followedToday));
339:   let ratioNote = "ヘッダーが読めないので比率を見ない";
340:   if (hdr && Number.isFinite(hdr.following) && Number.isFinite(hdr.followers) && hdr.followers > 0) {
341:     // 2026-10-12 x284: フォロワーが増えるほど目標を下げる（「徐々にフォロワー数の方が圧倒的に多くなるように」）
342:     // FOLLOW_RATIO_GLIDE="370:0.57,500:0.50,700:0.42,1000:0.33" を線形に補う。警戒＝目標＋0.05、下限＝目標−0.15
343:     if (process.env.FOLLOW_RATIO_GLIDE) {
344:       const pts = process.env.FOLLOW_RATIO_GLIDE.split(",").map((s) => s.split(":").map(Number)).filter((a) => a.length === 2 && a.every(isFinite)).sort((a, b) => a[0] - b[0]);
345:       if (pts.length) {
346:         const f = hdr.followers; let t = pts[0][1];
347:         if (f >= pts[pts.length - 1][0]) t = pts[pts.length - 1][1];
348:         else for (let k = 0; k < pts.length - 1; k++) { const [x0, y0] = pts[k], [x1, y1] = pts[k + 1]; if (f >= x0 && f <= x1) { t = y0 + (y1 - y0) * (f - x0) / (x1 - x0); break; } }
349:         TARGET_RATIO = t; CEIL_RATIO = t + 0.05; FLOOR_RATIO = Math.max(0.1, t - 0.15);
350:         log("比率の目標（GLIDE）: フォロワー " + f + " → 目標 " + t.toFixed(3) + " / 警戒 " + CEIL_RATIO.toFixed(3) + " / 下限 " + FLOOR_RATIO.toFixed(3));
351:       }
352:     }
353:     const ceilN = Math.floor(hdr.followers * CEIL_RATIO);
354:     const floorN = Math.floor(hdr.followers * FLOOR_RATIO);
355:     const over = hdr.following - ceilN;
356:     log("実数（ヘッダー）: フォロー中 " + hdr.following + " / フォロワー " + hdr.followers +
357:         " → 比率 " + (hdr.following / hdr.followers).toFixed(3) +
358:         "（目標 " + Math.floor(hdr.followers * TARGET_RATIO) + " 件 / 警戒 " + ceilN +
359:         " 件 / 下限 " + floorN + " 件）");
360:     const targetN = Math.floor(hdr.followers * TARGET_RATIO);
361:     if (hdr.following <= floorN) {
362:       quota = 0;
363:       ratioNote = "**下限 " + floorN + " 件 以下。外しすぎなので今回は外さない**";
364:     } else {
365:       // **目標より多い分だけ外す。** 今日の増分は数えない（記録に依存しない）
366:       // 2026-10-14 x289: 片思い（猶予を過ぎて返っていない）は比率に関係なく毎回 上限まで外す（利用者の指摘）。
367:       // 比率が目標以内でも片思いを残さない。目標を超えていれば、その分も同じ上限の中で外す
368:       quota = MAXN;
369:       if (quota === 0) {
370:         ratioNote = "**目標 " + targetN + " 件 以内。外さない**";
371:       } else if (over > 0) {
372:         ratioNote = "**警戒線 " + ceilN + " 件 を超えている。目標 " + targetN +
373:           " 件 まで戻す（あと " + (hdr.following - targetN) + " 件 / 今回 " + quota + " 件）**";
374:       } else {
375:         ratioNote = "**目標 " + targetN + " 件 へ寄せる（あと " + (hdr.following - targetN) +
376:           " 件 / 今回 " + quota + " 件）**";
377:       }
378:     }
379:   } else {
380:     log("**ヘッダーの実数が読めなかった。比率の判定をしない**（従来どおりの上限で動く）");
381:   }
382:   log("今日フォローした数: " + followedToday + " 件 → **今回の上限 " + quota + " 件**（" +
383:       ratioNote + " / 絶対上限 " + MAXN + "）");
384:   if (quota <= 0) {
385:     log("**外す必要が無い。ここで終わる。**");
386:     try { await page.close(); } catch (e) {}
387:     process.exit(0);
388:   }
389: 
390:   const ageDays = (h) => {
391:     const e = followedMap.get(h.toLowerCase()) || engaged.get(h.toLowerCase());
392:     if (!e || !e.at) return null;
393:     const t = new Date(e.at).getTime();
394:     return isFinite(t) ? (now - t) / 86400000 : null;
395:   };
396:   // **片思いのときは「反応をくれた人」で守らない**（2026-09-27 に利用者が選択）。
397:   // 相手はこちらをフォローしていないので、過去に反応があっても外してよい。
398:   // **相互は今までどおり守る。** ホワイトリストと猶予は片思いでも効かせる
399:   const protectedWhy = (h, oneWayStage) => {
400:     const k = h.toLowerCase();
401:     if (wl.has(k)) return "ホワイトリスト";
402:     if (engaged.has(k) && !(oneWayStage && ONEWAY_IGNORE_ENGAGED)) return "反応をくれた人";
403:     const d = ageDays(h);
404:     if (d !== null && d < GRACE_DAYS) return "フォローしてまだ " + Math.floor(d) + " 日（猶予 " + GRACE_DAYS + " 日）";
405:     return null;
406:   };
407: 
408:   // ① 片思い（フォロバが無い）。**いま誰も担当していない**
409:   // **覚えている未フォローは、そもそも一覧から除く。** 片思いにも相互にも入れない
410:   const knownNot = (h) => notFollowSet.has(String(h).toLowerCase());
411:   const followingReal = [...following].filter((h) => !knownNot(h));
412:   if (following.size !== followingReal.length) {
413:     log("走査 " + following.size + " 件 から 未フォロー " +
414:         (following.size - followingReal.length) + " 件 を除いた → " + followingReal.length + " 件");
415:   }
416:   const oneWay = followingReal.filter((h) => !lowerFollowers.has(h.toLowerCase()));
417:   // 相互（②③ の対象）
418:   const mutual = [...following].filter((h) => lowerFollowers.has(h.toLowerCase()));
419:   log("片思い: " + oneWay.length + " 件 / 相互: " + mutual.length + " 件");
420:   // x227: 外された人（前回はフォロワー・今回いない）と、フォロバ判定で外す予定日を過ぎた人を、片思いの先頭に並べる（2026-10-04 に指示）
421:   const FPREV = path.join(WS, "data", "follow-balance-followers-prev.json");
422:   // **フォロワーを読み切れたときだけ比べる。** 読み切れていないと、相互を「外された」と取り違える
423:   const fComplete = !!(hdr && Number.isFinite(hdr.followers) && followers.size >= hdr.followers);
424:   let prevF = null;
425:   try { prevF = new Set((JSON.parse(fs.readFileSync(FPREV, "utf8")).followers || []).map((x) => String(x).toLowerCase())); } catch (e) { prevF = null; }
426:   const x227Gone = new Set();
427:   if (fComplete && prevF) for (const h of oneWay) if (prevF.has(h.toLowerCase())) x227Gone.add(h.toLowerCase());
428:   const x227Due = new Set();
429:   try {
430:     const rf = JSON.parse(fs.readFileSync(ENGAGED, "utf8"));
431:     for (const [k, v] of Object.entries(rf)) {
432:       if (!v || typeof v !== "object" || v.followback_status !== "no" || v.unfollowed_at || !v.scheduled_unfollow_at) continue;
433:       if (new Date(v.scheduled_unfollow_at).getTime() < now) x227Due.add(String(k).replace(/^@/, "").toLowerCase());
434:     }
435:   } catch (e) {}
436:   const x227Rank = (h) => x227Gone.has(h.toLowerCase()) ? 0 : x227Due.has(h.toLowerCase()) ? 1 : 2;
437:   oneWay.sort((a, b) => x227Rank(a) - x227Rank(b));
438:   const x227Why = (h) => { const r = x227Rank(h); return r === 0 ? "外された（前回はフォロワー・今回いない）" : r === 1 ? "フォロバ無し・外す予定日を過ぎた" : "返していない�
439:   const x227Unf = [];
440:   log("外された: " + x227Gone.size + " 件" +
```

## follow-balance.js: 設定を読む定数（先頭 125 行のうち環境変数を読む行）
```
26: const WS = process.env.OPS_WS || path.join(process.env.HOME || "", ".openclaw", "workspace");
27: const CDP = process.env.CDP_URL || "http://127.0.0.1:18810";
28: const DRY = process.env.DRY_RUN === "1";
29: const MINN = Number(process.env.MIN_UNFOLLOW || 30);
30: const MAXN = Number(process.env.MAX_UNFOLLOW || 60);
31: const GRACE_DAYS = Number(process.env.GRACE_DAYS || 7);
32: const INACTIVE_DAYS = Number(process.env.INACTIVE_DAYS || 30);
33: const BIG = Number(process.env.BIG_FOLLOWERS || 5000);
34: const MAX_READS = Number(process.env.MAX_PROFILE_READS || 40);
40: const MODE = String(process.env.MODE || "all").toLowerCase();
41: const CACHE_MAX_H = Number(process.env.CACHE_MAX_H || 6);
43: const LIST_BUDGET_S = Number(process.env.LIST_BUDGET_S || 150);
47: const DECIDE_BUDGET_S = Number(process.env.DECIDE_BUDGET_S || 200);
49: const ONEWAY_IGNORE_ENGAGED = process.env.ONEWAY_IGNORE_ENGAGED !== "0";
```

## follower-snapshot.js（先頭から 140 行）
```
     111 /Users/ny/.openclaw/workspace/scripts/follower-snapshot.js
1: #!/usr/bin/env node
2: /**
3:  * follower-snapshot.js — Daily snapshot of @heng_ji31590 followers + diff vs previous.
4:  *
5:  * Process:
6:  *   1. Navigate to /heng_ji31590/followers
7:  *   2. Scroll to bottom (lazy-load all followers)
8:  *   3. Extract handle list
9:  *   4. Save data/follower-snapshots/YYYY-MM-DD.json
10:  *   5. Compare with previous day, emit "disappeared" list
11:  *   6. Slack alert if disappeared > 0
12:  *
13:  * Output JSON: {ok, today, count_today, count_prev, disappeared:[handles], new:[handles]}
14:  */
15: const fs = require("fs");
16: const path = require("path");
17: const https = require("https");
18: const { chromium } = require("playwright-core");
19: 
20: const CDP = process.env.CHROME_CDP_URL || "http://127.0.0.1:18810";
21: const USERNAME = "heng_ji31590";
22: const SNAPSHOT_DIR = "/Users/ny/.openclaw/workspace/data/follower-snapshots";
23: const SLACK_CHANNEL = "C0A5FKU7T5M";
24: const OWNER_USER_ID = "U0A5V22PVTQ";
25: const MAX_SCROLL_LOOPS = 60;
26: 
27: function out(o) { console.log(JSON.stringify(o)); }
28: 
29: async function slackPost(text) {
30:   // 2026-07-25 migrated: silent_slack.json kind-based routing via slack-notify.js
31:   try {
32:     const nx = require("./lib/slack-notify.js");
33:     return nx.notify(text, { kind: "follower-snapshot-daily" });
34:   } catch (e) {
35:     // fallback if lib load fails: no-op (don't spam)
36:     return Promise.resolve({ ok: false, error: "slack-notify-lib-missing" });
37:   }
38: }
39: 
40: async function scrollLoadFollowers(page) {
41:   const handles = new Set();
42:   let prevSize = 0, stagnant = 0;
43:   for (let i = 0; i < MAX_SCROLL_LOOPS; i++) {
44:     const batch = await page.evaluate(() => {
45:       const cells = document.querySelectorAll('[data-testid="UserCell"]');
46:       const out = [];
47:       for (const c of cells) {
48:         const link = c.querySelector('a[href^="/"]');
49:         if (!link) continue;
50:         const href = link.getAttribute("href");
51:         const m = href.match(/^\/([^/]+)$/);
52:         if (m && !["i", "home", "search", "notifications", "messages"].includes(m[1])) out.push(m[1]);
53:       }
54:       return out;
55:     });
56:     for (const h of batch) handles.add(h);
57:     if (handles.size === prevSize) {
58:       stagnant++;
59:       if (stagnant >= 3) break;
60:     } else stagnant = 0;
61:     prevSize = handles.size;
62:     await page.evaluate(() => window.scrollBy(0, 1200));
63:     await page.waitForTimeout(1500);
64:   }
65:   return Array.from(handles);
66: }
67: 
68: async function main() {
69:   fs.mkdirSync(SNAPSHOT_DIR, { recursive: true });
70:   const today = new Date().toISOString().slice(0, 10);
71:   const todayPath = path.join(SNAPSHOT_DIR, `${today}.json`);
72: 
73:   // 2026-08-09: 専用ウィンドウで作業する。Jordan のウィンドウには絶対に触れない。
74:   const { openWorkTab } = require("./lib/work-window.js");
75:   const _w = await openWorkTab("follower-snapshot");
76:   const browser = _w.browser;
77:   const page = _w.page;
78:   await page.setViewportSize({ width: 1280, height: 1800 });
79:   try {
80:     await page.goto(`https://x.com/${USERNAME}/followers`, { waitUntil: "domcontentloaded", timeout: 30000 });
81:     try { await page.waitForSelector('[data-testid="UserCell"], [data-testid="UserName"]', { timeout: 10000 }); } catch {}
82:     await page.waitForTimeout(2500);
83: 
84:     const handles = await scrollLoadFollowers(page);
85:     fs.writeFileSync(todayPath, JSON.stringify({ taken_at: new Date().toISOString(), username: USERNAME, count: handles.length, followers: handles.sort() }, null, 2));
86: 
87:     // Diff with previous snapshot
88:     const allSnaps = fs.readdirSync(SNAPSHOT_DIR).filter(f => f.endsWith(".json") && f < `${today}.json`).sort();
89:     let disappeared = [], added = [], prevCount = null;
90:     if (allSnaps.length > 0) {
91:       const prev = JSON.parse(fs.readFileSync(path.join(SNAPSHOT_DIR, allSnaps[allSnaps.length - 1]), "utf8"));
92:       const prevSet = new Set(prev.followers || []);
93:       const todaySet = new Set(handles);
94:       disappeared = [...prevSet].filter(h => !todaySet.has(h));
95:       added = [...todaySet].filter(h => !prevSet.has(h));
96:       prevCount = prev.count;
97:     }
98: 
99:     if (disappeared.length > 0) {
100:       const list = disappeared.slice(0, 25).map(h => "@" + h).join(", ");
101:       await slackPost(`<@${OWNER_USER_ID}> 📉 フォロワー減少 ${disappeared.length}件 (今日 ${handles.length} / 前日 ${prevCount}): ${list}${disappeared.length > 25 ? "..." : ""}\n→ unfollow
102:     }
103: 
104:     out({ ok: true, today, count_today: handles.length, count_prev: prevCount, disappeared: disappeared.length, new: added.length, snapshot_path: todayPath });
105:   } finally {
106:     await page.close();
107:     await browser.close();
108:   }
109: }
110: 
111: main().catch(e => { out({ ok: false, error: e.message }); process.exit(1); });
```
