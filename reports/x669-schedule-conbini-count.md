# コンビニの都道府県別店舗数を予約する（2026-12-12 21:20:27 JST・$0）

## 0. 予約時刻
```
  JST 2026-12-17 11:51 ／ UTC 2026-12-17T02:51:00.000Z ／ いまから 6631 分後
```

## 1. 画像 2 枚を origin/main から取る
```
  1-chain.jpg        145390 bytes
  2-map.jpg          211204 bytes
  対象 2 枚 / 取れた 2 枚
```

## 2. 文面を確かめて積む
```
  [1/2] 文字 130 ／ 重み 232
  [2/2] 文字 145 ／ 重み 147
  冒頭（👇まで）の重み 232
  ALT: 1枚目 183字 ／ 2枚目 133字
OK 積んだ: x-blog-20261217-conbini-count
```

## 3. 12/17 11:51 に 1 回だけ走るジョブ
```
  bootstrap rc=0 
```

## 4. 載ったことの証拠（print で見る）
```
  	path = /Users/ny/Library/LaunchAgents/com.dailyhack.publish-conbini-count-oneshot.plist
  	state = not running
  	program = /bin/bash
  	runs = 0
  → **載っている**
```

## 取り消すとき
```bash
  launchctl bootout gui/501/com.dailyhack.publish-conbini-count-oneshot; rm -f "/Users/ny/Library/LaunchAgents/com.dailyhack.publish-conbini-count-oneshot.plist" "/Users/ny/.openclaw/workspace/scripts/publish-conbini-count-oneshot.sh"
```

**LLM を呼んでいない（$0／回・$0／日・$0／月）。常駐させない。**
