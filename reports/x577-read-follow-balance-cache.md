# follow-balance の一覧のキャッシュを読む（2026-12-05 01:00 JST・読むだけ・$0）

## 1. キャッシュとして読んでいるファイル
```
37://   MODE=collect  一覧だけ取ってキャッシュに書いて終わる（スクロールが重い）
38://   MODE=decide   キャッシュを読んで判定する（プロフィールを開く分が重い）
39://   MODE 未指定   従来どおり通しで走る
40:const MODE = String(process.env.MODE || "all").toLowerCase();
41:const CACHE_MAX_H = Number(process.env.CACHE_MAX_H || 6);
52:const STATE = path.join(WS, "data", "follow-balance-state.json");
55:const LISTS = path.join(WS, "data", "follow-balance-lists.json");
59:const NOTFOLLOW = path.join(WS, "data", "follow-balance-notfollowing.json");
227:  if (MODE === "decide") {
231:    catch (e) { log("**一覧のキャッシュが読めない。MODE=collect を先に走らせる。** " + String(e.message).slice(0, 80)); await page.close(); process.exit(0); }
233:    if (!isFinite(ageH) || ageH > CACHE_MAX_H) {
262:    if (MODE === "collect") {
263:      log("=== MODE=collect なのでここで終わる（判定はしない） ===");
280:  { let n = 0; try { const j = JSON.parse(fs.readFileSync(require("path").join(process.env.HOME, ".openclaw/workspace/data/follow-balance-empty.json"), "utf8")); const lim = Date.now() - 7 * 86400000; for (const [k, 
415:  const FPREV = path.join(WS, "data", "follow-balance-followers-prev.json");
569:          if (why && why.empty) { try { let j = {}; try { j = JSON.parse(fs.readFileSync(require("path").join(process.env.HOME, ".openclaw/workspace/data/follow-balance-empty.json"), "utf8")); } catch (e) {} const k 
```

## 2. data の中の follow-balance 系ファイル（日時・大きさ）
```
Dec 4 22:01 67805 badge-followback-state.json
Nov 17 12:55 4321 follow-balance-empty.json
Dec 4 20:40 12128 follow-balance-followers-prev.json
Dec 4 20:40 29564 follow-balance-lists.json
Dec 4 21:06 8278 follow-balance-notfollowing.json
Dec 4 21:06 113847 follow-balance-state.json
Nov 13 11:03 660 follow-watchdog-state.json
Dec 4 22:01 119152 followed.json
Nov 13 08:00 108 follower-daily-report-state.json
May 24 2026 1577 follower-history.json
Dec 5 00:36 4160 follower-snapshots
Aug 22 19:37 124 follower-target-config.json
Aug 22 19:37 125 follower-target-config.json.bak
Jun 6 2026 160 following-snapshots
Aug 2 20:45 4531 refollow-blacklist.json
May 20 2026 24 refollow-may18-done.flag
Dec 4 21:06 580805 reply-followers.json
Sep 13 19:41 106178 reply-followers.json.bak-20260913-194151
Sep 13 19:44 165093 reply-followers.json.bak-20260913-194413
Sep 15 02:01 174282 reply-followers.json.bak-20260915-020121
Nov 13 20:31 19477 unfollow-cleanup-state.json
Jul 19 23:06 742 unfollow-whitelist.json
May 9 2026 1817 unfollow_batch.json
Oct 3 21:03 96 x-follower-300
Oct 18 20:57 96 x-follower-500
```

## 3. 各ファイルの件数（JSON の配列・オブジェクトの長さ）
```
badge-followback-state.json : 3 件 processed,followed_back,initialized
follow-balance-empty.json : 66 件 takuya10288561,blogucci,nounaikanojo,brandonkhill,lalafanlazona,yuyan_pace
follow-balance-followers-prev.json : 2 件 at,followers
follow-balance-lists.json : 5 件 at,me,following,followers,secs
follow-balance-notfollowing.json : 491 件 
follow-balance-state.json : 836 件 noa0rz,jun_01_,alohamiler,Umaane33,uorokushoten,isse501
follow-watchdog-state.json : 8 件 ts,severity,counts,src24,src72,reasons
followed.json : 2 件 followed,stats
follower-daily-report-state.json : 3 件 last_run,consec_behind,last_pace_actual
follower-history.json : 1 件 snapshots
follower-target-config.json : 5 件 version,target,deadline,baseline_count,baseline_date
refollow-blacklist.json : 3 件 handles,count,last_updated
reply-followers.json : 1100 件 mao_otk_tw,cpaky1,sukesankoba,fxmeitantei,feldoman0504,STARPayment07
unfollow-cleanup-state.json : 9 件 version,phase,started_at,target_ratio_phase_a,current_ratio,unfollow_log
unfollow-whitelist.json : 5 件 version,description,last_updated,whitelist,notes
unfollow_batch.json : 3 件 timestamp,total_inactive,accounts
```

## 4. 集める（collect）の設定と直近のログ
```
ai.openclaw.auto-detect-and-unfollow-inactive.plist
ai.openclaw.auto-detect-and-unfollow-inactive.plist.bak-x352
ai.openclaw.badge-followback.plist
ai.openclaw.badge-followback.plist.bak-20260913-030908
ai.openclaw.badge-followback.plist.bak-x299
ai.openclaw.badge-followback.plist.bak-x352
ai.openclaw.badge-followback.plist.bak-x480
ai.openclaw.badge-followback.plist.bak-x500
ai.openclaw.badge-followback.plist.broken.20260822-170925
ai.openclaw.competitor-follower-follow.plist
--- ai.openclaw.follow-balance.plist
	<key>StartCalendarInterval</key>
	<array>
--
			<key>Hour</key>
			<integer>11</integer>
			<key>Minute</key>
			<integer>45</integer>
--
			<key>Hour</key>
			<integer>20</integer>
			<key>Minute</key>
			<integer>15</integer>
--
			<key>Hour</key>
			<integer>15</integer>
			<key>Minute</key>
			<integer>15</integer>
```

## 5. ログの中の collect の行（直近）
```
--- follow-balance.log
70:[2026-09-27T12:37:50.789Z] === MODE=collect なのでここで終わる（判定はしない） ===
72:[2026-09-27T12:42:37.774Z] キャッシュから読んだ（0.1 時間 前）: フォロー中 274 / フォロワー 311
102:[2026-09-27T13:01:09.812Z] キャッシュから読んだ（0.4 時間 前）: フォロー中 274 / フォロワー 311
192:[2026-09-27T15:22:24.502Z] キャッシュから読んだ（0.0 時間 前）: フォロー中 271 / フォロワー 311
473:[2026-09-28T14:06:52.175Z] === MODE=collect なのでここで終わる（判定はしない） ===
527:[2026-09-28T15:37:23.457Z] キャッシュから読んだ（1.3 時間 前）: フォロー中 190 / フォロワー 317
534:[2026-09-28T15:51:39.397Z] キャッシュから読んだ（1.5 時間 前）: フォロー中 190 / フォロワー 317
```

**読むだけ（$0）。**
