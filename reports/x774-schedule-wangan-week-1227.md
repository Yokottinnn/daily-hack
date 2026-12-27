# 今週の湾岸ニュースを予約する（2026-12-27 12:43:19 JST・$0）

## 0. 予約時刻
```
  JST 2026-12-27 20:11 ／ UTC 2026-12-27T11:11:00.000Z ／ いまから 448 分後
```

## 1. 画像 2 枚を origin/main から取る
```
  1-cover.jpg        325152 bytes
  2-yotei.jpg        199182 bytes
  対象 2 枚 / 取れた 2 枚
```

## 2. 文面を確かめて積む
```
  [1/2] 文字 565 ／ 重み 932
  [2/2] 文字 88 ／ 重み 106
  冒頭（👇まで）の重み 141
  ALT: 1枚目 194字 ／ 2枚目 349字
OK 積んだ: x-news-20261227-wangan-week-1227
```

## 3. 12/27 20:11 に 1 回だけ走るジョブ
```
  bootstrap rc=0 
```

## 4. 載ったことの証拠（print で見る）
```
  	path = /Users/ny/Library/LaunchAgents/com.dailyhack.publish-wangan-week-1227-oneshot.plist
  	state = not running
  	program = /bin/bash
  	runs = 0
  → **載っている**
```

## 取り消すとき
```bash
  launchctl bootout gui/501/com.dailyhack.publish-wangan-week-1227-oneshot; rm -f "/Users/ny/Library/LaunchAgents/com.dailyhack.publish-wangan-week-1227-oneshot.plist" "/Users/ny/.openclaw/workspace/scripts/publish-wangan-week-1227-oneshot.sh"
```

**LLM を呼んでいない（$0／回・$0／日・$0／月）。常駐させない。**
