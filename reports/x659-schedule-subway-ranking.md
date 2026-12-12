# 地下鉄の駅の乗降人員を予約する（2026-12-12 18:24:19 JST・$0）

## 0. 予約時刻
```
  JST 2026-12-14 11:58 ／ UTC 2026-12-14T02:58:00.000Z ／ いまから 2494 分後
```

## 1. 画像 5 枚を origin/main から取る
```
  1-metro.jpg        180661 bytes
  2-shinjuku.jpg     190667 bytes
  x3-marunouchi.jpg   141569 bytes
  x4-oedo.jpg        144042 bytes
  x5-lines.jpg       180645 bytes
  対象 5 枚 / 取れた 5 枚
```

## 2. 文面を確かめて積む
```
  [1/2] 文字 142 ／ 重み 239
  [2/2] 文字 139 ／ 重み 147
  冒頭（👇まで）の重み 239
  ALT: 1枚目 178字 ／ 2枚目 119字 ／ 3枚目 251字 ／ 4枚目 247字 ／ 5枚目 222字
OK 積んだ: x-blog-20261214-subway-station-ranking
```

## 3. 12/14 11:58 に 1 回だけ走るジョブ
```
  bootstrap rc=0 
```

## 4. 載ったことの証拠（print で見る）
```
  	path = /Users/ny/Library/LaunchAgents/com.dailyhack.publish-subway-ranking-oneshot.plist
  	state = not running
  	program = /bin/bash
  	runs = 0
  → **載っている**
```

## 取り消すとき
```bash
  launchctl bootout gui/501/com.dailyhack.publish-subway-ranking-oneshot; rm -f "/Users/ny/Library/LaunchAgents/com.dailyhack.publish-subway-ranking-oneshot.plist" "/Users/ny/.openclaw/workspace/scripts/publish-subway-ranking-oneshot.sh"
```

**LLM を呼んでいない（$0／回・$0／日・$0／月）。常駐させない。**
