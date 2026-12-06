# 片思いをフォローしてきたジョブ（2026-12-06 14:43 JST・読むだけ・$0）

## 1. 一覧（2026-12-05T13:34:20.472Z）
```
フォロー中の一覧 689 件 ／ そのうち片思い（フォロワーに居ない）118 件
followed.json の記録 608 件 ／ 値の形（1 件・ハンドルは出さない）:
{"handle":"rata_tsumitate","followed_at":"2026-06-23T15:50:40.190Z","source":"badge-followback","verified":true,"status":"unfollowed","unfollowed_at":"2026-06-26T05:00:30.756Z","ghost_detected":true}
```

## 2. 片思いの内訳（記録の source ごと）
```
 118  (記録なし)  （一覧全体では 689）
```

## 3. 日ごと（11/5 以降）: フォローした数 ／ そのうち今は片思い
```
2026-11-05    4 ／   0
2026-11-06    7 ／   0
2026-11-07    5 ／   0
2026-11-08    4 ／   0
2026-11-09    5 ／   0
2026-11-10    5 ／   0
2026-11-11    9 ／   0
2026-11-12    9 ／   0
2026-11-13    6 ／   0
2026-11-14    1 ／   0
2026-11-15    2 ／   0
2026-11-16    4 ／   0
2026-11-17    7 ／   0
2026-11-18    4 ／   0
2026-11-19    6 ／   0
2026-11-20    5 ／   0
2026-11-21    2 ／   0
2026-11-22    7 ／   0
2026-11-23    7 ／   0
2026-11-24    6 ／   0
2026-11-25   11 ／   0
2026-11-26    2 ／   0
2026-11-27    5 ／   0
2026-11-28    4 ／   0
2026-11-29    5 ／   0
2026-11-30    6 ／   0
2026-12-01    5 ／   0
2026-12-02    6 ／   0
2026-12-03    9 ／   0
2026-12-04    9 ／   0
2026-12-05    4 ／   0
```

## 4. フォローを押すスクリプト（名前だけ）
```
audit-wrong-unfollows.js
auto_detect_and_unfollow_inactive.js
badge-followback.js
batch_activity_update.js
canary-silent-gap.js
check-unfollowed-status.js
check_accounts_activity.js
competitor-follower-follow.js
daily-action-norm.js
daily-follow-summary.js
detect_inactive_accounts.js
fetch-following.js
follow-balance.js
follow-handle.js
follow-via-playwright.js
follower-growth-monitor.js
follower-snapshot.js
hashtag-follow.js
incoming-reply-watcher.js
monthly-kpi-report.js
mutual-prune.js
pipeline-heartbeat.js
probe-followback-truth.js
refollow-may18-incident.js
reply-followback-check.js
reply-followers-cleanup.js
revenge-unfollow.js
scan_and_update_activity.js
unfollow-cleanup.js
unfollow-handle.js
```

## 5. 各ジョブの 1 回あたりの上限・起動回数（plist の環境変数と起動時刻）
```
[competitor-follower-follow]  "FOLLOW_MAX_FOLLOWERS" => "4999" "FOLLOW_MIN_RATIO" => "0.7" "Hour" => 11 "Minute" => 30 "Hour" => 20 "Minute" => 45 
[hashtag-follow]  "FOLLOW_MAX_FOLLOWERS" => "4999" "FOLLOW_MIN_RATIO" => "0.7" "Hour" => 10 "Minute" => 15 "Hour" => 17 "Minute" => 0 
[badge-followback]  "FOLLOWBACK_MAX_PER_RUN" => "25" "Hour" => 21 "Minute" => 50 "Hour" => 8 "Minute" => 50 "Hour" => 16 "Minute" => 20 
[reply-followback-check]  "Hour" => 1 "Minute" => 15 "Hour" => 13 "Minute" => 15 
[x-follower-follow] plist なし
[follow-daily]  "UNFOLLOW_MAX_PER_RUN" => "20" 
[follow-morning] plist なし
```
