# 温泉ランキングを予約する（2026-12-05 02:21:14 JST・$0）

## 0. 予約時刻
```
  JST 2026-12-05 12:08 ／ UTC 2026-12-05T03:08:00.000Z ／ いまから 587 分後
```

## 1. 画像 3 枚を origin/main から取る
```
  1-source.jpg       227181 bytes
  2-stay.jpg         203508 bytes
  3-others.jpg       282643 bytes
  対象 3 枚 / 取れた 3 枚
```

## 2. 文面を確かめて積む
```
  [1/2] 文字 144 ／ 重み 265
  [2/2] 文字 108 ／ 重み 117
  冒頭（👇まで）の重み 265
  ALT: 1枚目 377字 ／ 2枚目 228字 ／ 3枚目 253字
OK 積んだ: x-blog-20261205-onsen-ranking
```

## 3. 12/5 12:08 に 1 回だけ走るジョブ
```
  bootstrap rc=0 
```

## 4. 載ったことの証拠（print で見る）
```
  	path = /Users/ny/Library/LaunchAgents/com.dailyhack.publish-onsen-ranking-oneshot.plist
  	state = not running
  	program = /bin/bash
  	runs = 0
  → **載っている**
```

## 取り消すとき
```bash
  launchctl bootout gui/501/com.dailyhack.publish-onsen-ranking-oneshot; rm -f "/Users/ny/Library/LaunchAgents/com.dailyhack.publish-onsen-ranking-oneshot.plist" "/Users/ny/.openclaw/workspace/scripts/publish-onsen-ranking-oneshot.sh"
```

**LLM を呼んでいない（$0／回・$0／日・$0／月）。常駐させない。**
