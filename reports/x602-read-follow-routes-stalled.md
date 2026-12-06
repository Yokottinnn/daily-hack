# 自分から探してフォローする経路が止まっている理由（2026-12-06 14:44 JST・読むだけ・$0）

## competitor-follower-follow
### launchd
```
plist: Library/LaunchAgents/ai.openclaw.competitor-follower-follow.plist（Label ai.openclaw.competitor-follower-follow）
	path = /Users/ny/Library/LaunchAgents/ai.openclaw.competitor-follower-follow.plist
	state = not running
	program = /bin/bash
	stdout path = /Users/ny/.openclaw/workspace/logs/competitor-follower-follow.log
	stderr path = /Users/ny/.openclaw/workspace/logs/competitor-follower-follow-err.log
	runs = 3
Array { Dict { Hour = 11 Minute = 30 } Dict { Hour = 20 Minute = 45 } } 
Print: Entry, ":StartInterval", Does Not Exist
Dict {
    COMPETITOR_FOLLOW_DAILY_CAP = 20
    FOLLOW_MAX_FOLLOWERS = 4999
    FORCE_RUN = 1
    FOLLOW_MIN_RATIO = 0.7
}
```
### ログの末尾（日付の入った行 12 行）
```
-- .openclaw/workspace/logs/competitor-follower-follow.log（最終更新 12-06 12:46）
[2026-12-06T03:38:53.604Z]   @<伏せ>: ❌ exec err
[2026-12-06T03:39:23.718Z]   @<伏せ>: ❌ exec err
[2026-12-06T03:42:28.368Z]   @<伏せ>: ✅
[2026-12-06T03:42:58.499Z]   @<伏せ>: ❌ exec err
[2026-12-06T03:43:28.911Z]   @<伏せ>: ❌ exec err
[2026-12-06T03:43:59.158Z]   @<伏せ>: ❌ exec err
[2026-12-06T03:44:29.275Z]   @<伏せ>: ❌ exec err
[2026-12-06T03:44:59.374Z]   @<伏せ>: ❌ exec err
[2026-12-06T03:45:29.488Z]   @<伏せ>: ❌ exec err
[2026-12-06T03:45:59.608Z]   @<伏せ>: ❌ exec err
[2026-12-06T03:46:29.726Z]   @<伏せ>: ❌ exec err
[2026-12-06T03:46:59.739Z] === end: 2/20 OK ===
-- .openclaw/workspace/logs/competitor-follower-follow-err.log（最終更新 12-06 12:46）
```
### 止める条件の行（スクリプト）
```
.openclaw/workspace/scripts/competitor-follower-follow.js
8: * cap: COMPETITOR_FOLLOW_DAILY_CAP (default 10)
39:const DAILY_CAP = parseInt(process.env.COMPETITOR_FOLLOW_DAILY_CAP || "10", 10);
120:  if ((todayDow === 0 || todayDow === 1) && !process.env.FORCE_RUN) {
121:    log(`=== competitor-follower SKIP (day=${todayDow}, Sun/Mon skip policy) ===`);
122:    process.exit(0);
127:  log(`=== competitor-follower start: target=@${competitor} (day-rotation index=${dayIndex}/${COMPETITORS.length-1}) cap=${DAILY_CAP} ===`);
136:    process.exit(2);
140:  const targets = scrapedHandles.filter(h => !followed.has(h.toLowerCase())).slice(0, DAILY_CAP);
144:    await slackPost(`<@${OWNER_USER_ID}> 🌐 Tier B (@${competitor}): 全 follower 既 follow か対象なし、skip`);
145:    return;
```

## hashtag-follow
### launchd
```
plist: Library/LaunchAgents/ai.openclaw.hashtag-follow.plist（Label ai.openclaw.hashtag-follow）
	path = /Users/ny/Library/LaunchAgents/ai.openclaw.hashtag-follow.plist
	state = not running
	program = /bin/bash
	stdout path = /Users/ny/.openclaw/workspace/logs/hashtag-follow.log
	stderr path = /Users/ny/.openclaw/workspace/logs/hashtag-follow-err.log
	runs = 3
Array { Dict { Hour = 10 Minute = 15 } Dict { Hour = 17 Minute = 0 } } 
Print: Entry, ":StartInterval", Does Not Exist
Dict {
    HASHTAG_FOLLOW_DAILY_CAP = 20
    FORCE_RUN = 1
    FOLLOW_MAX_FOLLOWERS = 4999
    FOLLOW_MIN_RATIO = 0.7
}
```
### ログの末尾（日付の入った行 12 行）
```
-- .openclaw/workspace/logs/hashtag-follow.log（最終更新 12-06 12:45）
[2026-12-05T08:00:26.242Z] === hashtag-follow start (cap=20) ===
[2026-12-05T08:03:26.501Z] trend candidates: 0
[2026-12-05T08:03:26.514Z] unique new authors: 0
[2026-12-05T08:03:26.519Z] today already follows: 4 (A:1+B:3) / DAILY_CAP=20 / remaining=16
[2026-12-05T08:03:26.519Z] picks: 0 authors
[2026-12-05T08:03:26.521Z] === end: 0/0 OK ===
[2026-12-06T03:42:59.056Z] === hashtag-follow start (cap=20) ===
[2026-12-06T03:45:59.520Z] trend candidates: 1
[2026-12-06T03:45:59.537Z] unique new authors: 0
[2026-12-06T03:45:59.544Z] today already follows: 2 (A:0+B:2) / DAILY_CAP=20 / remaining=18
[2026-12-06T03:45:59.544Z] picks: 0 authors
[2026-12-06T03:45:59.548Z] === end: 0/0 OK ===
-- .openclaw/workspace/logs/hashtag-follow-err.log（最終更新 12-06 12:33）
```
### 止める条件の行（スクリプト）
```
.openclaw/workspace/scripts/hashtag-follow.js
13: * Daily cap: env HASHTAG_FOLLOW_DAILY_CAP (default 10)
30:const DAILY_CAP = parseInt(process.env.HASHTAG_FOLLOW_DAILY_CAP || "10", 10);
87:  if ((todayDow === 0 || todayDow === 1) && !process.env.FORCE_RUN) {
88:    log(`=== hashtag-follow SKIP (day=${todayDow}, Sun/Mon skip policy) ===`);
89:    process.exit(0);
92:  log(`=== hashtag-follow start (cap=${DAILY_CAP}) ===`);
100:    process.exit(2);
107:    log(`trend-detect output parse failed`); process.exit(3);
129:  const remaining = Math.max(0, DAILY_CAP - usedToday);  // ※ Tier A 内の cap、他 source とは別計算がベターだがまず合算 conservative
130:  log(`today already follows: ${usedToday} (A:${alreadyTodayA}+B:${alreadyTodayB}) / DAILY_CAP=${DAILY_CAP} / remaining=${remaining}`);
134:    await slackPost(`<@${OWNER_USER_ID}> 🏷️ Tier A hashtag-follow: cap到達でskip (today=${usedToday}/${DAILY_CAP})`);
135:    return;
177:  await slackPost(`<@${OWNER_USER_ID}> 🏷️ Tier A hashtag-follow 完了: ${ok}/${results.length} follow OK (今日合計 follow ≈${usedToday + ok}/${DAILY_CAP})`);
```

## x-follower-follow
### launchd
```
plist が無い
ai.openclaw.follow-daily.plist.disabled
ai.openclaw.follow-morning.plist.disabled
ai.openclaw.follow-up-reply.plist.disabled-20260517
```
### ログの末尾（日付の入った行 12 行）
```
-- .openclaw/workspace/logs/x-follower-follow.log（最終更新 05-09 01:48）
-- .openclaw/workspace/logs/x-follower-follow-err.log（最終更新 05-09 01:48）
```
### 止める条件の行（スクリプト）
```
スクリプトが見つからない
```

## follow-daily
### launchd
```
plist: Library/LaunchAgents/ai.openclaw.unfollow-daily.plist（Label Error Reading File: /Users/ny/Library/LaunchAgents/ai.openclaw.unfollow-daily.plist）
Unexpected character { at line 1 Error Reading File: /Users/ny/Library/LaunchAgents/ai.openclaw.unfollow-daily.plist 
Unexpected character { at line 1
Unexpected character { at line 1
Error Reading File: /Users/ny/Library/LaunchAgents/ai.openclaw.unfollow-daily.plist
```
### ログの末尾（日付の入った行 12 行）
```
-- .openclaw/workspace/logs/follow-daily.log（最終更新 06-07 15:13）
-- .openclaw/workspace/logs/follow-daily-err.log（最終更新 05-10 14:00）
```
### 止める条件の行（スクリプト）
```
スクリプトが見つからない
```

## follow-morning
### launchd
```
plist が無い
ai.openclaw.follow-morning.plist.disabled
ai.openclaw.follow-daily.plist.disabled
ai.openclaw.follow-morning.plist.disabled
ai.openclaw.follow-up-reply.plist.disabled-20260517
```
### ログの末尾（日付の入った行 12 行）
```
-- .openclaw/workspace/logs/follow-morning.log（最終更新 06-02 08:00）
-- .openclaw/workspace/logs/follow-morning-err.log（最終更新 05-11 08:00）
```
### 止める条件の行（スクリプト）
```
スクリプトが見つからない
```

## 間隔の台帳（x-action-ledger.json）直近
```
```
