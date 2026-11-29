# Rocket Now の紹介の投稿を予約する（2026-11-29 21:09:52 JST・$0）

## 0. 予約時刻
```
  JST 2026-11-30 12:08 ／ UTC 2026-11-30T03:08:00.000Z ／ いまから 899 分後
```

## 1. 画像 2 枚を origin/main から取る
```
  1-cover.jpg        136670 bytes
  2-coupons.jpg      163668 bytes
  対象 2 枚 / 取れた 2 枚
```

## 2. 文面を確かめて積む
```
  文字 274 ／ 冒頭の重み 110 ／ 全体 397
  ALT: 1枚目 114字 ／ 2枚目 150字
OK 積んだ: x-poikatsu-20261130-rocketnow-invite
```

## 3. 11/30 12:08 に 1 回だけ走るジョブ
```
  bootstrap rc=0 
```

## 4. 載ったことの証拠（print で見る）
```
  	path = /Users/ny/Library/LaunchAgents/com.dailyhack.publish-rocketnow-invite-oneshot.plist
  	state = not running
  	program = /bin/bash
  	runs = 0
  → **載っている**
```

## 取り消すとき
```bash
  launchctl bootout gui/501/com.dailyhack.publish-rocketnow-invite-oneshot; rm -f "/Users/ny/Library/LaunchAgents/com.dailyhack.publish-rocketnow-invite-oneshot.plist" "/Users/ny/.openclaw/workspace/scripts/publish-rocketnow-invite-oneshot.sh"
```

**LLM を呼んでいない（$0／回・$0／日・$0／月）。常駐させない。**
