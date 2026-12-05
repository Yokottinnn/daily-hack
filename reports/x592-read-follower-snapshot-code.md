# follower-snapshot のコード（2026-12-05 23:41 JST・読むだけ・$0）

## plist の実行コマンド
```
plist: Library/LaunchAgents/ai.openclaw.follower-snapshot.plist
	<key>ProgramArguments</key>
	<array>
		<string>/bin/bash</string>
		<string>-lc</string>
		<string>cd ~/.openclaw/workspace &amp;&amp; SLACK_BOT_TOKEN=$(jq -r .channels.slack.botToken ~/.openclaw/openclaw.json) /usr/local/bin/node scripts/follower-snapshot.js &gt;&gt; logs/follower-snapshot.log 2&gt;&amp;1</string>
	</array>
	<key>StandardErrorPath</key>
	<string>~/.openclaw/workspace/logs/follower-snapshot.stderr.log</string>
	<key>StandardOutPath</key>
```

## スクリプト: cd /Users/ny/.openclaw/workspace &amp;&amp; SLACK_BOT_TOKEN=$(jq -r .channels.slack.botToken /Users/ny/.openclaw/openclaw.json) /usr/local/bin/node scripts/follower-snapshot.js
```
見つからない
```

## 直近の記録の件数だけ（日付・count・followers 配列の長さ）
```
2026-12-04.json count 465 配列 465 取得 2026-12-04T15:36:16.455Z
2026-12-03.json count 616 配列 616 取得 2026-12-03T15:36:45.431Z
2026-12-02.json count 618 配列 618 取得 2026-12-02T15:36:43.753Z
2026-12-01.json count 619 配列 619 取得 2026-12-01T15:36:39.532Z
2026-11-30.json count 619 配列 619 取得 2026-11-30T15:36:41.136Z
2026-11-29.json count 620 配列 620 取得 2026-11-29T15:36:41.091Z
2026-11-28.json count 622 配列 622 取得 2026-11-28T15:36:47.435Z
2026-11-27.json count 623 配列 623 取得 2026-11-27T15:36:43.250Z
```

## ログの末尾
```
{"ok":true,"today":"2026-11-15","count_today":622,"count_prev":624,"disappeared":11,"new":9,"snapshot_path":"/Users/ny/.openclaw/workspace/data/follower-snapshots/2026-11-15.json"}
{"ok":true,"today":"2026-11-16","count_today":625,"count_prev":622,"disappeared":10,"new":13,"snapshot_path":"/Users/ny/.openclaw/workspace/data/follower-snapshots/2026-11-16.json"}
{"ok":true,"today":"2026-11-17","count_today":624,"count_prev":625,"disappeared":12,"new":11,"snapshot_path":"/Users/ny/.openclaw/workspace/data/follower-snapshots/2026-11-17.json"}
{"ok":true,"today":"2026-11-18","count_today":613,"count_prev":624,"disappeared":13,"new":2,"snapshot_path":"/Users/ny/.openclaw/workspace/data/follower-snapshots/2026-11-18.json"}
{"ok":true,"today":"2026-11-19","count_today":622,"count_prev":613,"disappeared":7,"new":16,"snapshot_path":"/Users/ny/.openclaw/workspace/data/follower-snapshots/2026-11-19.json"}
{"ok":true,"today":"2026-11-20","count_today":620,"count_prev":622,"disappeared":12,"new":10,"snapshot_path":"/Users/ny/.openclaw/workspace/data/follower-snapshots/2026-11-20.json"}
{"ok":true,"today":"2026-11-21","count_today":620,"count_prev":620,"disappeared":9,"new":9,"snapshot_path":"/Users/ny/.openclaw/workspace/data/follower-snapshots/2026-11-21.json"}
{"ok":true,"today":"2026-11-22","count_today":611,"count_prev":620,"disappeared":19,"new":10,"snapshot_path":"/Users/ny/.openclaw/workspace/data/follower-snapshots/2026-11-22.json"}
{"ok":true,"today":"2026-11-23","count_today":621,"count_prev":611,"disappeared":5,"new":15,"snapshot_path":"/Users/ny/.openclaw/workspace/data/follower-snapshots/2026-11-23.json"}
{"ok":true,"today":"2026-11-24","count_today":621,"count_prev":621,"disappeared":7,"new":7,"snapshot_path":"/Users/ny/.openclaw/workspace/data/follower-snapshots/2026-11-24.json"}
{"ok":true,"today":"2026-11-25","count_today":624,"count_prev":621,"disappeared":16,"new":19,"snapshot_path":"/Users/ny/.openclaw/workspace/data/follower-snapshots/2026-11-25.json"}
{"ok":true,"today":"2026-11-26","count_today":623,"count_prev":624,"disappeared":15,"new":14,"snapshot_path":"/Users/ny/.openclaw/workspace/data/follower-snapshots/2026-11-26.json"}
{"ok":true,"today":"2026-11-27","count_today":623,"count_prev":623,"disappeared":8,"new":8,"snapshot_path":"/Users/ny/.openclaw/workspace/data/follower-snapshots/2026-11-27.json"}
{"ok":true,"today":"2026-11-28","count_today":622,"count_prev":623,"disappeared":11,"new":10,"snapshot_path":"/Users/ny/.openclaw/workspace/data/follower-snapshots/2026-11-28.json"}
{"ok":true,"today":"2026-11-29","count_today":620,"count_prev":622,"disappeared":10,"new":8,"snapshot_path":"/Users/ny/.openclaw/workspace/data/follower-snapshots/2026-11-29.json"}
{"ok":true,"today":"2026-11-30","count_today":619,"count_prev":620,"disappeared":8,"new":7,"snapshot_path":"/Users/ny/.openclaw/workspace/data/follower-snapshots/2026-11-30.json"}
{"ok":true,"today":"2026-12-01","count_today":619,"count_prev":619,"disappeared":8,"new":8,"snapshot_path":"/Users/ny/.openclaw/workspace/data/follower-snapshots/2026-12-01.json"}
{"ok":true,"today":"2026-12-02","count_today":618,"count_prev":619,"disappeared":12,"new":11,"snapshot_path":"/Users/ny/.openclaw/workspace/data/follower-snapshots/2026-12-02.json"}
{"ok":true,"today":"2026-12-03","count_today":616,"count_prev":618,"disappeared":15,"new":13,"snapshot_path":"/Users/ny/.openclaw/workspace/data/follower-snapshots/2026-12-03.json"}
{"ok":true,"today":"2026-12-04","count_today":465,"count_prev":616,"disappeared":162,"new":11,"snapshot_path":"/Users/ny/.openclaw/workspace/data/follower-snapshots/2026-12-04.json"}
```
