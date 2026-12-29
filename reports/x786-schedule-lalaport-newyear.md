# ららぽーと豊洲の元日営業を予約する（2026-12-29 21:38:33 JST・$0）

## 0. 予約時刻
```
  JST 2026-12-30 12:06 ／ UTC 2026-12-30T03:06:00.000Z ／ いまから 868 分後
```

## 1. 画像 2 枚を origin/main から取る
```
  1-official.jpg     307332 bytes
  2-list.jpg         133667 bytes
  対象 2 枚 / 取れた 2 枚
```

## 2. 文面を確かめて積む
```
  [1/2] 文字 144 ／ 重み 239
  [2/2] 文字 205 ／ 重み 176
  冒頭（👇まで）の重み 239
  ALT: 1枚目 70字 ／ 2枚目 164字
OK 積んだ: x-news-20261230-lalaport-newyear
```

## 3. 12/30 12:06 に 1 回だけ走るジョブ
```
  bootstrap rc=0 
```

## 4. 載ったことの証拠（print で見る）
```
  	path = /Users/ny/Library/LaunchAgents/com.dailyhack.publish-lalaport-newyear-oneshot.plist
  	state = not running
  	program = /bin/bash
  	runs = 0
  → **載っている**
```

## 取り消すとき
```bash
  launchctl bootout gui/501/com.dailyhack.publish-lalaport-newyear-oneshot; rm -f "/Users/ny/Library/LaunchAgents/com.dailyhack.publish-lalaport-newyear-oneshot.plist" "/Users/ny/.openclaw/workspace/scripts/publish-lalaport-newyear-oneshot.sh"
```

**LLM を呼んでいない（$0／回・$0／日・$0／月）。常駐させない。**
