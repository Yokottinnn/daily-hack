# おせち2027を予約する（2026-12-06 00:42:11 JST・$0）

## 0. 予約時刻
```
  JST 2026-12-08 11:52 ／ UTC 2026-12-08T02:52:00.000Z ／ いまから 3550 分後
```

## 1. 画像 9 枚を origin/main から取る
```
  1-ichiran.jpg      156203 bytes
  2-hishou.jpg       265262 bytes
  3-nozomi.jpg       254628 bytes
  4-hakata.jpg       253946 bytes
  5-saiko.jpg        197312 bytes
  6-kouga.jpg        253931 bytes
  7-omoiyari.jpg     228467 bytes
  8-omotenashi.jpg   240011 bytes
  9-tsunuga.jpg      221144 bytes
  対象 9 枚 / 取れた 9 枚
```

## 2. 文面を確かめて積む
```
  [1/2] 文字 147 ／ 重み 268
  [2/2] 文字 106 ／ 重み 97
  冒頭（👇まで）の重み 268
  ALT: 1枚目 350字 ／ 2枚目 135字 ／ 3枚目 154字 ／ 4枚目 124字 ／ 5枚目 131字 ／ 6枚目 147字 ／ 7枚目 140字 ／ 8枚目 162字 ／ 9枚目 128字
OK 積んだ: x-blog-20261208-osechi-2027
```

## 3. 12/8 11:52 に 1 回だけ走るジョブ
```
  bootstrap rc=0 
```

## 4. 載ったことの証拠（print で見る）
```
  	path = /Users/ny/Library/LaunchAgents/com.dailyhack.publish-osechi-2027-oneshot.plist
  	state = not running
  	program = /bin/bash
  	runs = 0
  → **載っている**
```

## 取り消すとき
```bash
  launchctl bootout gui/501/com.dailyhack.publish-osechi-2027-oneshot; rm -f "/Users/ny/Library/LaunchAgents/com.dailyhack.publish-osechi-2027-oneshot.plist" "/Users/ny/.openclaw/workspace/scripts/publish-osechi-2027-oneshot.sh"
```

**LLM を呼んでいない（$0／回・$0／日・$0／月）。常駐させない。**
