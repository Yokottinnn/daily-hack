# 有明の新春300本引きを予約する（2026-12-30 01:07:25 JST・$0）

## 0. 予約時刻
```
  JST 2026-12-31 12:02 ／ UTC 2026-12-31T03:02:00.000Z ／ いまから 2095 分後
```

## 1. 画像 2 枚を origin/main から取る
```
  1-official.jpg     236751 bytes
  2-numbers.jpg      149998 bytes
  対象 2 枚 / 取れた 2 枚
```

## 2. 文面を確かめて積む
```
  [1/2] 文字 157 ／ 重み 258
  [2/2] 文字 78 ／ 重み 76
  冒頭（👇まで）の重み 258
  ALT: 1枚目 113字 ／ 2枚目 284字
OK 積んだ: x-news-20261231-ariake-shinshun-300
```

## 3. 12/31 12:02 に 1 回だけ走るジョブ
```
  bootstrap rc=0 
```

## 4. 載ったことの証拠（print で見る）
```
  	path = /Users/ny/Library/LaunchAgents/com.dailyhack.publish-ariake-shinshun-oneshot.plist
  	state = not running
  	program = /bin/bash
  	runs = 0
  → **載っている**
```

## 取り消すとき
```bash
  launchctl bootout gui/501/com.dailyhack.publish-ariake-shinshun-oneshot; rm -f "/Users/ny/Library/LaunchAgents/com.dailyhack.publish-ariake-shinshun-oneshot.plist" "/Users/ny/.openclaw/workspace/scripts/publish-ariake-shinshun-oneshot.sh"
```

**LLM を呼んでいない（$0／回・$0／日・$0／月）。常駐させない。**
