# 湾岸の年末年始を予約する（2026-12-06 00:06:50 JST・$0）

## 0. 予約時刻
```
  JST 2026-12-07 12:07 ／ UTC 2026-12-07T03:07:00.000Z ／ いまから 2161 分後
```

## 1. 画像 6 枚を origin/main から取る
```
  1-ichiran.jpg      123941 bytes
  2-comiket.jpg      220347 bytes
  3-daibaku.jpg      327718 bytes
  4-momoiro.jpg       82287 bytes
  5-tsukiji.jpg      127960 bytes
  6-washington.jpg   238523 bytes
  対象 6 枚 / 取れた 6 枚
```

## 2. 文面を確かめて積む
```
  [1/2] 文字 554 ／ 重み 936
  [2/2] 文字 96 ／ 重み 121
  冒頭（👇まで）の重み 196
  ALT: 1枚目 181字 ／ 2枚目 145字 ／ 3枚目 124字 ／ 4枚目 111字 ／ 5枚目 62字 ／ 6枚目 121字
OK 積んだ: x-news-20261207-wangan-yearend-1205
```

## 3. 12/7 12:07 に 1 回だけ走るジョブ
```
  bootstrap rc=0 
```

## 4. 載ったことの証拠（print で見る）
```
  	path = /Users/ny/Library/LaunchAgents/com.dailyhack.publish-wangan-yearend-oneshot.plist
  	state = not running
  	program = /bin/bash
  	runs = 0
  → **載っている**
```

## 取り消すとき
```bash
  launchctl bootout gui/501/com.dailyhack.publish-wangan-yearend-oneshot; rm -f "/Users/ny/Library/LaunchAgents/com.dailyhack.publish-wangan-yearend-oneshot.plist" "/Users/ny/.openclaw/workspace/scripts/publish-wangan-yearend-oneshot.sh"
```

**LLM を呼んでいない（$0／回・$0／日・$0／月）。常駐させない。**
