# DAIBAKUSHOW を予約する（2026-12-06 22:41:05 JST・$0）

## 0. 予約時刻
```
  JST 2026-12-09 18:23 ／ UTC 2026-12-09T09:23:00.000Z ／ いまから 4062 分後
```

## 1. 画像 5 枚を origin/main から取る
```
  x1-official.jpg    321583 bytes
  x2-point.jpg       291077 bytes
  x3-first.jpg       311232 bytes
  x4-second.jpg      317722 bytes
  x5-added.jpg       116124 bytes
  対象 5 枚 / 取れた 5 枚
```

## 2. 文面を確かめて積む
```
  [1/2] 文字 159 ／ 重み 266
  [2/2] 文字 191 ／ 重み 231
  冒頭（👇まで）の重み 266
  ALT: 1枚目 140字 ／ 2枚目 186字 ／ 3枚目 204字 ／ 4枚目 194字 ／ 5枚目 180字
OK 積んだ: x-news-20261209-daibakushow
```

## 3. 12/9 18:23 に 1 回だけ走るジョブ
```
  bootstrap rc=0 
```

## 4. 載ったことの証拠（print で見る）
```
  	path = /Users/ny/Library/LaunchAgents/com.dailyhack.publish-daibakushow-oneshot.plist
  	state = not running
  	program = /bin/bash
  	runs = 0
  → **載っている**
```

## 取り消すとき
```bash
  launchctl bootout gui/501/com.dailyhack.publish-daibakushow-oneshot; rm -f "/Users/ny/Library/LaunchAgents/com.dailyhack.publish-daibakushow-oneshot.plist" "/Users/ny/.openclaw/workspace/scripts/publish-daibakushow-oneshot.sh"
```

**LLM を呼んでいない（$0／回・$0／日・$0／月）。常駐させない。**
