# ごみを予約する（2026-12-24 20:34:07 JST・$0）

## 0. 予約時刻
```
  JST 2026-12-24 20:43 ／ UTC 2026-12-24T11:43:00.000Z ／ いまから 9 分後
```

## 1. 画像 2 枚を origin/main から取る
```
  1-saisho.jpg       126043 bytes
  2-table.jpg        191202 bytes
  対象 2 枚 / 取れた 2 枚
```

## 2. 文面を確かめて積む
```
  [1/2] 文字 948 ／ 重み 1541
  [2/2] 文字 255 ／ 重み 223
  冒頭（👇まで）の重み 233
  ALT: 1枚目 193字 ／ 2枚目 111字
OK 積んだ: x-news-20261224-chuo-gomi
```

## 3. 12/18 12:13 に 1 回だけ走るジョブ
```
  bootstrap rc=0 
```

## 4. 載ったことの証拠（print で見る）
```
  	path = /Users/ny/Library/LaunchAgents/com.dailyhack.publish-chuo-gomi-oneshot.plist
  	state = not running
  	program = /bin/bash
  	runs = 0
  → **載っている**
```

## 取り消すとき
```bash
  launchctl bootout gui/501/com.dailyhack.publish-chuo-gomi-oneshot; rm -f "/Users/ny/Library/LaunchAgents/com.dailyhack.publish-chuo-gomi-oneshot.plist" "/Users/ny/.openclaw/workspace/scripts/publish-chuo-gomi-oneshot.sh"
```

**LLM を呼んでいない（$0／回・$0／日・$0／月）。常駐させない。**
