# Rocket Now の紹介の投稿を予約する（2026-11-30 02:40:24 JST・$0）

## 0. 予約時刻
```
  JST 2026-11-30 09:07 ／ UTC 2026-11-30T00:07:00.000Z ／ いまから 387 分後
```

## 1. 画像 2 枚を origin/main から取る
```
  3-logo-cover.jpg   125504 bytes
  4-coupons-logo.jpg   161963 bytes
  対象 2 枚 / 取れた 2 枚
```

## 2. 文面を確かめて積む
```
  文字 303 ／ 冒頭の重み 202 ／ 全体 455
  ALT: 1枚目 136字 ／ 2枚目 185字
OK 積んだ: x-poikatsu-20261130-rocketnow-invite-2
```

## 3. 11/30 9:07 に 1 回だけ走るジョブ
```
  bootstrap rc=0 
```

## 4. 載ったことの証拠（print で見る）
```
  	path = /Users/ny/Library/LaunchAgents/com.dailyhack.publish-rocketnow-invite2-oneshot.plist
  	state = not running
  	program = /bin/bash
  	runs = 0
  → **載っている**
```

## 取り消すとき
```bash
  launchctl bootout gui/501/com.dailyhack.publish-rocketnow-invite2-oneshot; rm -f "/Users/ny/Library/LaunchAgents/com.dailyhack.publish-rocketnow-invite2-oneshot.plist" "/Users/ny/.openclaw/workspace/scripts/publish-rocketnow-invite2-oneshot.sh"
```

**LLM を呼んでいない（$0／回・$0／日・$0／月）。常駐させない。**
