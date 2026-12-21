# 来日まとめを予約する（2026-12-21 18:55:34 JST・$0）

## 0. 予約時刻
```
  JST 2026-12-22 12:11 ／ UTC 2026-12-22T03:11:00.000Z ／ いまから 1036 分後
```

## 1. 画像 2 枚を origin/main から取る
```
  1-collage.jpg      280924 bytes
  2-list.jpg         147030 bytes
  対象 2 枚 / 取れた 2 枚
```

## 2. 文面を確かめて積む
```
  [1/2] 文字 717 ／ 重み 1178
  [2/2] 文字 304 ／ 重み 233
  冒頭（👇まで）の重み 125
  ALT: 1枚目 369字 ／ 2枚目 349字
OK 積んだ: x-news-20261222-artists-2027
```

## 3. 12/19 12:09 に 1 回だけ走るジョブ
```
  bootstrap rc=0 
```

## 4. 載ったことの証拠（print で見る）
```
  	path = /Users/ny/Library/LaunchAgents/com.dailyhack.publish-artists-2027-r2-oneshot.plist
  	state = not running
  	program = /bin/bash
  	runs = 0
  → **載っている**
```

## 取り消すとき
```bash
  launchctl bootout gui/501/com.dailyhack.publish-artists-2027-r2-oneshot; rm -f "/Users/ny/Library/LaunchAgents/com.dailyhack.publish-artists-2027-r2-oneshot.plist" "/Users/ny/.openclaw/workspace/scripts/publish-artists-2027-r2-oneshot.sh"
```

**LLM を呼んでいない（$0／回・$0／日・$0／月）。常駐させない。**
