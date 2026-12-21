# Jリーグの観客動員を予約する（2026-12-21 18:55:45 JST・$0）

## 0. 予約時刻
```
  JST 2026-12-23 19:57 ／ UTC 2026-12-23T10:57:00.000Z ／ いまから 2942 分後
```

## 1. 画像 2 枚を origin/main から取る
```
  1-rank.jpg         187486 bytes
  2-hiroshima.jpg    227526 bytes
  対象 2 枚 / 取れた 2 枚
```

## 2. 文面を確かめて積む
```
  [1/2] 文字 162 ／ 重み 240
  [2/2] 文字 158 ／ 重み 159
  冒頭（👇まで）の重み 240
  ALT: 1枚目 313字 ／ 2枚目 290字
OK 積んだ: x-blog-20261223-jleague-attendance
```

## 3. 12/16 12:14 に 1 回だけ走るジョブ
```
  bootstrap rc=0 
```

## 4. 載ったことの証拠（print で見る）
```
  	path = /Users/ny/Library/LaunchAgents/com.dailyhack.publish-jleague-attendance-r2-oneshot.plist
  	state = not running
  	program = /bin/bash
  	runs = 0
  → **載っている**
```

## 取り消すとき
```bash
  launchctl bootout gui/501/com.dailyhack.publish-jleague-attendance-r2-oneshot; rm -f "/Users/ny/Library/LaunchAgents/com.dailyhack.publish-jleague-attendance-r2-oneshot.plist" "/Users/ny/.openclaw/workspace/scripts/publish-jleague-attendance-r2-oneshot.sh"
```

**LLM を呼んでいない（$0／回・$0／日・$0／月）。常駐させない。**
