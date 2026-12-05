# 今週の湾岸ニュース第3回を予約する（2026-12-05 17:16:20 JST・$0）

## 0. 予約時刻
```
  JST 2026-12-06 20:12 ／ UTC 2026-12-06T11:12:00.000Z ／ いまから 1616 分後
```

## 1. 画像 2 枚を origin/main から取る
```
  1-cover.jpg        282439 bytes
  2-yotei.jpg        178335 bytes
  対象 2 枚 / 取れた 2 枚
```

## 2. 文面を確かめて積む
```
  [1/2] 文字 669 ／ 重み 1143
  [2/2] 文字 96 ／ 重み 121
  冒頭（👇まで）の重み 219
  ALT: 1枚目 291字 ／ 2枚目 370字
OK 積んだ: x-news-20261206-wangan-week-1206
```

## 3. 12/6 20:12 に 1 回だけ走るジョブ
```
  bootstrap rc=0 
```

## 4. 載ったことの証拠（print で見る）
```
  	path = /Users/ny/Library/LaunchAgents/com.dailyhack.publish-wangan-week-1206-oneshot.plist
  	state = not running
  	program = /bin/bash
  	runs = 0
  → **載っている**
```

## 取り消すとき
```bash
  launchctl bootout gui/501/com.dailyhack.publish-wangan-week-1206-oneshot; rm -f "/Users/ny/Library/LaunchAgents/com.dailyhack.publish-wangan-week-1206-oneshot.plist" "/Users/ny/.openclaw/workspace/scripts/publish-wangan-week-1206-oneshot.sh"
```

**LLM を呼んでいない（$0／回・$0／日・$0／月）。常駐させない。**
