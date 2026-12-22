# post_queue.json を書くもの（2026-12-22 23:11:03 JST・読むだけ）

## 書き込みのあるスクリプト（writeFileSync / rename を含むもの）
```
9  auto-x-publisher.js
5  poll-approvals.js
5  auto-blog-promo-publisher.js
4  queue-manager.js
4  auto-reply.js
3  space-approved-posts.js
3  incoming-reply-watcher.js
2  v3-violation-watchdog.js
2  sheet-sync.js
2  resend-stuck-drafts.js
2  redraft-with-new-image.js
2  post-metrics-collector.js
2  pipeline-heartbeat.js
2  pipeline-guardian.js
2  monthly-kpi-report.js
2  import-manual-image.js
2  follow-up-reply.js
2  daily-task-audit.js
2  auto-thread-chainifier.js
1  thread-guard.js
1  send-draft-to-slack.js
1  scheduled-entry-watchdog.js
1  generate-design-prompt.js
1  canary-silent-gap.js
1  boost-watch.js
```

## 12:10〜12:20 と 18:25〜18:35 に更新されたログ（ログの名前と最終更新）
```
12:10 publish-ariake-xmas-ws-oneshot.log
12:10 publish-xmas-market-hikaku-oneshot.log
12:11 publish-artists-2027-oneshot.log
12:11 publish-artists-2027-r2-oneshot-err.log
12:11 publish-artists-2027-r2-oneshot-out.log
12:11 publish-tsukiji-december-oneshot-err.log
12:11 publish-tsukiji-december-oneshot-out.log
12:11 publish-tsukiji-december-oneshot.log
12:13 publish-camp-koyomi-oneshot-err.log
12:13 publish-camp-koyomi-oneshot-out.log
12:13 publish-live-2027-oneshot-err.log
12:13 publish-live-2027-oneshot-out.log
12:14 poll-approvals-err.log
12:14 publish-artists-2027-r2-oneshot.log
12:14 publish-live-2027-oneshot.log
12:14 publish-subway-ranking-oneshot-err.log
12:14 publish-subway-ranking-oneshot-out.log
12:15 publish-camp-koyomi-oneshot.log
12:15 publish-jleague-attendance-oneshot.log
12:20 lalaport-guard-1112.log
18:27 canary-silent-gap-err.log
18:27 canary-silent-gap.log
18:30 draft-eve-err.log
18:30 draft-eve.log
```

## queue-manager の書き込み方（先頭 30 行・書く部分）
```
34:  fs.writeFileSync(tmp, JSON.stringify(q, null, 2));
35:  fs.renameSync(tmp, QUEUE_PATH);
182:          fs.writeFileSync(tmp, JSON.stringify(st, null, 2));
183:          fs.renameSync(tmp, dmStatePath);
```
