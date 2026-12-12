# 有明の12月の手作りを予約する（2026-12-12 18:24:16 JST・$0）

## 0. 予約時刻
```
  JST 2026-12-13 12:07 ／ UTC 2026-12-13T03:07:00.000Z ／ いまから 1063 分後
```

## 1. 画像 3 枚を origin/main から取る
```
  x1-official.jpg    252373 bytes
  x2-steps.jpg       120989 bytes
  x3-cookie.jpg      110437 bytes
  対象 3 枚 / 取れた 3 枚
```

## 2. 文面を確かめて積む
```
  [1/2] 文字 603 ／ 重み 1057
  [2/2] 文字 125 ／ 重み 104
  冒頭（👇まで）の重み 229
  ALT: 1枚目 172字 ／ 2枚目 191字 ／ 3枚目 232字
OK 積んだ: x-news-20261213-ariake-xmas-ws
```

## 3. 12/13 12:07 に 1 回だけ走るジョブ
```
  bootstrap rc=0 
```

## 4. 載ったことの証拠（print で見る）
```
  	path = /Users/ny/Library/LaunchAgents/com.dailyhack.publish-ariake-xmas-ws-oneshot.plist
  	state = not running
  	program = /bin/bash
  	runs = 0
  → **載っている**
```

## 取り消すとき
```bash
  launchctl bootout gui/501/com.dailyhack.publish-ariake-xmas-ws-oneshot; rm -f "/Users/ny/Library/LaunchAgents/com.dailyhack.publish-ariake-xmas-ws-oneshot.plist" "/Users/ny/.openclaw/workspace/scripts/publish-ariake-xmas-ws-oneshot.sh"
```

**LLM を呼んでいない（$0／回・$0／日・$0／月）。常駐させない。**
