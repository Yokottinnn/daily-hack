# 無料シャトルバスを予約する（2026-12-13 21:20:43 JST・$0）

## 0. 予約時刻
```
  JST 2026-12-17 12:07 ／ UTC 2026-12-17T03:07:00.000Z ／ いまから 5207 分後
```

## 1. 画像 2 枚を origin/main から取る
```
  1-official.jpg     336099 bytes
  2-timetable.jpg    159827 bytes
  対象 2 枚 / 取れた 2 枚
```

## 2. 文面を確かめて積む
```
  [1/2] 文字 158 ／ 重み 270
  [2/2] 文字 190 ／ 重み 255
  冒頭（👇まで）の重み 270
  ALT: 1枚目 138字 ／ 2枚目 242字
OK 積んだ: x-news-20261217-teamlab-shuttle
```

## 3. 12/17 12:07 に 1 回だけ走るジョブ
```
  bootstrap rc=0 
```

## 4. 載ったことの証拠（print で見る）
```
  	path = /Users/ny/Library/LaunchAgents/com.dailyhack.publish-teamlab-shuttle-oneshot.plist
  	state = not running
  	program = /bin/bash
  	runs = 0
  → **載っている**
```

## 取り消すとき
```bash
  launchctl bootout gui/501/com.dailyhack.publish-teamlab-shuttle-oneshot; rm -f "/Users/ny/Library/LaunchAgents/com.dailyhack.publish-teamlab-shuttle-oneshot.plist" "/Users/ny/.openclaw/workspace/scripts/publish-teamlab-shuttle-oneshot.sh"
```

**LLM を呼んでいない（$0／回・$0／日・$0／月）。常駐させない。**
