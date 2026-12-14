# Wish Neon Park を予約する（2026-12-15 01:06:24 JST・$0）

## 0. 予約時刻
```
  JST 2026-12-21 11:56 ／ UTC 2026-12-21T02:56:00.000Z ／ いまから 9290 分後
```

## 1. 画像 2 枚を origin/main から取る
```
  1-official.jpg     139185 bytes
  2-neon.jpg         170850 bytes
  対象 2 枚 / 取れた 2 枚
```

## 2. 文面を確かめて積む
```
  [1/2] 文字 155 ／ 重み 267
  [2/2] 文字 93 ／ 重み 86
  冒頭（👇まで）の重み 267
  ALT: 1枚目 96字 ／ 2枚目 242字
OK 積んだ: x-news-20261221-wish-neon-park
```

## 3. 12/21 11:56 に 1 回だけ走るジョブ
```
  bootstrap rc=0 
```

## 4. 載ったことの証拠（print で見る）
```
  	path = /Users/ny/Library/LaunchAgents/com.dailyhack.publish-wish-neon-park-oneshot.plist
  	state = not running
  	program = /bin/bash
  	runs = 0
  → **載っている**
```

## 取り消すとき
```bash
  launchctl bootout gui/501/com.dailyhack.publish-wish-neon-park-oneshot; rm -f "/Users/ny/Library/LaunchAgents/com.dailyhack.publish-wish-neon-park-oneshot.plist" "/Users/ny/.openclaw/workspace/scripts/publish-wish-neon-park-oneshot.sh"
```

**LLM を呼んでいない（$0／回・$0／日・$0／月）。常駐させない。**
