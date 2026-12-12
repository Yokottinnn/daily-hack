# 今週の湾岸ニュース第3回を予約する（2026-12-12 21:00:34 JST・$0）

## 0. 予約時刻
```
  JST 2026-12-13 19:54 ／ UTC 2026-12-13T10:54:00.000Z ／ いまから 1374 分後
```

## 1. 画像 2 枚を origin/main から取る
```
  1-cover.jpg        308391 bytes
  2-yotei.jpg        197571 bytes
  対象 2 枚 / 取れた 2 枚
```

## 2. 文面を確かめて積む
```
  [1/2] 文字 714 ／ 重み 1223
  [2/2] 文字 92 ／ 重み 112
  冒頭（👇まで）の重み 241
  ALT: 1枚目 250字 ／ 2枚目 463字
OK 積んだ: x-news-20261213-wangan-week-1213
```

## 3. 12/13 19:54 に 1 回だけ走るジョブ
```
  bootstrap rc=0 
```

## 4. 載ったことの証拠（print で見る）
```
  	path = /Users/ny/Library/LaunchAgents/com.dailyhack.publish-wangan-week-1213-oneshot.plist
  	state = not running
  	program = /bin/bash
  	runs = 0
  → **載っている**
```

## 取り消すとき
```bash
  launchctl bootout gui/501/com.dailyhack.publish-wangan-week-1213-oneshot; rm -f "/Users/ny/Library/LaunchAgents/com.dailyhack.publish-wangan-week-1213-oneshot.plist" "/Users/ny/.openclaw/workspace/scripts/publish-wangan-week-1213-oneshot.sh"
```

**LLM を呼んでいない（$0／回・$0／日・$0／月）。常駐させない。**
