# ららぽーと豊洲のPayPayを予約する（2026-12-12 21:20:15 JST・$0）

## 0. 予約時刻
```
  JST 2026-12-13 08:43 ／ UTC 2026-12-12T23:43:00.000Z ／ いまから 683 分後
```

## 1. 画像 2 枚を origin/main から取る
```
  1-official.jpg     178869 bytes
  2-calendar.jpg     117061 bytes
  対象 2 枚 / 取れた 2 枚
```

## 2. 文面を確かめて積む
```
  [1/1] 文字 154 ／ 重み 265
  重み 265
  ALT: 1枚目 145字 ／ 2枚目 180字
OK 積んだ: x-poikatsu-20261213-lalaport-paypay
```

## 3. 12/13 08:43 に 1 回だけ走るジョブ
```
  bootstrap rc=0 
```

## 4. 載ったことの証拠（print で見る）
```
  	path = /Users/ny/Library/LaunchAgents/com.dailyhack.publish-lalaport-paypay-1213-oneshot.plist
  	state = not running
  	program = /bin/bash
  	runs = 0
  → **載っている**
```

## 取り消すとき
```bash
  launchctl bootout gui/501/com.dailyhack.publish-lalaport-paypay-1213-oneshot; rm -f "/Users/ny/Library/LaunchAgents/com.dailyhack.publish-lalaport-paypay-1213-oneshot.plist" "/Users/ny/.openclaw/workspace/scripts/publish-lalaport-paypay-1213-oneshot.sh"
```

**LLM を呼んでいない（$0／回・$0／日・$0／月）。常駐させない。**
