# 新豊洲のクリスマスマーケット入場無料をいますぐ出す（2026-12-03 21:18:28 JST・$0）

## 0. 予約時刻
```
  JST 2026-12-03 22:05 ／ UTC 2026-12-03T13:05:00.000Z ／ いまから 47 分後
```

## 1. 画像 2 枚を origin/main から取る
```
  1-official.jpg     191438 bytes
  2-points.jpg       204903 bytes
  対象 2 枚 / 取れた 2 枚
```

## 2. 文面を確かめて積む
```
  文字 174 ／ 冒頭の重み 249 ／ 全体 273
  ALT: 1枚目 139字 ／ 2枚目 176字
OK 積んだ: x-news-20261203-shintoyosu-xmas-free
```

## 3. 1 回だけ走るジョブ（すぐ kickstart する）
```
  bootstrap rc=0 
```

## 4. 載ったことの証拠（print で見る）
```
  	path = /Users/ny/Library/LaunchAgents/com.dailyhack.publish-shintoyosu-xmas-free-oneshot.plist
  	state = not running
  	program = /bin/bash
  	runs = 0
  → **載っている**
```

## 5. いますぐ走らせる（kickstart）
```
  kickstart rc=0
[2026-12-03 21:18:29] start
[post-via-playwright] attached 2/2 image(s)
{"ok":false,"step":"alt-text","error":"編集画面で 1 枚目を特定できない（at=-1） thumbs=[\"blob:https://x.com/4f614282-8372-4f1c-a075-f0a55776c078\",\"blob:https://x.com/1cb720f9-d7c6-4741-b79b-3ef2645d3048\"] dialog_imgs=[]"}
[wb] t1=null t2=null ok=false
[2026-12-03 21:18:54] done rc=0
```

## 取り消すとき
```bash
  launchctl bootout gui/501/com.dailyhack.publish-shintoyosu-xmas-free-oneshot; rm -f "/Users/ny/Library/LaunchAgents/com.dailyhack.publish-shintoyosu-xmas-free-oneshot.plist" "/Users/ny/.openclaw/workspace/scripts/publish-shintoyosu-xmas-free-oneshot.sh"
```

**LLM を呼んでいない（$0／回・$0／日・$0／月）。常駐させない。**
