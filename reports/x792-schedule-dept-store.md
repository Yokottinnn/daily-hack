# 百貨店の売上ランキングを予約する（2026-12-30 07:23:38 JST・$0）

## 0. 予約時刻
```
  JST 2027-01-02 12:13 ／ UTC 2027-01-02T03:13:00.000Z ／ いまから 4610 分後
```

## 1. 画像 3 枚を origin/main から取る
```
  1-rank.jpg         150281 bytes
  2-move.jpg         278351 bytes
  3-map.jpg          146896 bytes
  対象 3 枚 / 取れた 3 枚
```

## 2. 文面を確かめて積む
```
  [1/2] 文字 128 ／ 重み 212
  [2/2] 文字 159 ／ 重み 176
  冒頭（👇まで）の重み 212
  ALT: 1枚目 230字 ／ 2枚目 145字 ／ 3枚目 179字
OK 積んだ: x-blog-20270102-dept-store-ranking
```

## 3. 1/2 12:13 に 1 回だけ走るジョブ
```
  bootstrap rc=0 
```

## 4. 載ったことの証拠（print で見る）
```
  	path = /Users/ny/Library/LaunchAgents/com.dailyhack.publish-dept-store-oneshot.plist
  	state = not running
  	program = /bin/bash
  	runs = 0
  → **載っている**
```

## 取り消すとき
```bash
  launchctl bootout gui/501/com.dailyhack.publish-dept-store-oneshot; rm -f "/Users/ny/Library/LaunchAgents/com.dailyhack.publish-dept-store-oneshot.plist" "/Users/ny/.openclaw/workspace/scripts/publish-dept-store-oneshot.sh"
```

**LLM を呼んでいない（$0／回・$0／日・$0／月）。常駐させない。**
