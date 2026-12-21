# ライブ2027を予約する（2026-12-21 18:55:37 JST・$0）

## 0. 予約時刻
```
  JST 2026-12-22 20:08 ／ UTC 2026-12-22T11:08:00.000Z ／ いまから 1513 分後
```

## 1. 画像 2 枚を origin/main から取る
```
  1-collage.jpg      297170 bytes
  2-list.jpg         127652 bytes
  対象 2 枚 / 取れた 2 枚
```

## 2. 文面を確かめて積む
```
  [1/2] 文字 589 ／ 重み 929
  [2/2] 文字 216 ／ 重み 201
  冒頭（👇まで）の重み 81
  ALT: 1枚目 258字 ／ 2枚目 207字
OK 積んだ: x-news-20261222-live-2027
```

## 3. 12/18 12:13 に 1 回だけ走るジョブ
```
  bootstrap rc=0 
```

## 4. 載ったことの証拠（print で見る）
```
  	path = /Users/ny/Library/LaunchAgents/com.dailyhack.publish-live-2027-r2-oneshot.plist
  	state = not running
  	program = /bin/bash
  	runs = 0
  → **載っている**
```

## 取り消すとき
```bash
  launchctl bootout gui/501/com.dailyhack.publish-live-2027-r2-oneshot; rm -f "/Users/ny/Library/LaunchAgents/com.dailyhack.publish-live-2027-r2-oneshot.plist" "/Users/ny/.openclaw/workspace/scripts/publish-live-2027-r2-oneshot.sh"
```

**LLM を呼んでいない（$0／回・$0／日・$0／月）。常駐させない。**
