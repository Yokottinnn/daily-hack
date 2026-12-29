# 福袋まとめを予約する（2026-12-29 20:48:47 JST・$0）

## 0. 予約時刻
```
  JST 2026-12-29 21:07 ／ UTC 2026-12-29T12:07:00.000Z ／ いまから 19 分後
```

## 1. 画像 4 枚を origin/main から取る
```
  1-cafe.jpg         191764 bytes
  2-sweets.jpg       208865 bytes
  3-burger.jpg       207800 bytes
  4-meal.jpg         219986 bytes
  対象 4 枚 / 取れた 4 枚
```

## 2. 文面を確かめて積む
```
  [1/2] 文字 357 ／ 重み 665
  [2/2] 文字 79 ／ 重み 52
  冒頭（👇まで）の重み 81
  ALT: 1枚目 310字 ／ 2枚目 288字 ／ 3枚目 271字 ／ 4枚目 262字
OK 積んだ: x-blog-20261229-fukubukuro-matome
```

## 3. 12/29 21:07 に 1 回だけ走るジョブ
```
  bootstrap rc=0 
```

## 4. 載ったことの証拠（print で見る）
```
  	path = /Users/ny/Library/LaunchAgents/com.dailyhack.publish-fukubukuro-matome-oneshot.plist
  	state = not running
  	program = /bin/bash
  	runs = 0
  → **載っている**
```

## 取り消すとき
```bash
  launchctl bootout gui/501/com.dailyhack.publish-fukubukuro-matome-oneshot; rm -f "/Users/ny/Library/LaunchAgents/com.dailyhack.publish-fukubukuro-matome-oneshot.plist" "/Users/ny/.openclaw/workspace/scripts/publish-fukubukuro-matome-oneshot.sh"
```

**LLM を呼んでいない（$0／回・$0／日・$0／月）。常駐させない。**
