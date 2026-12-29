# あけおめを予約する（2026-12-30 01:07:22 JST・$0）

## 0. 予約時刻
```
  JST 2027-01-01 08:08 ／ UTC 2026-12-31T23:08:00.000Z ／ いまから 3301 分後
```

## 1. 画像 1 枚を origin/main から取る
```
  1-card-a.gif      1890292 bytes
  対象 1 枚 / 取れた 1 枚
```

## 2. 文面を確かめて積む
```
  [1/1] 文字 118 ／ 重み 215
  冒頭（👇まで）の重み 215
  ALT: 1枚目 180字
OK 積んだ: x-social-20270101-newyear
```

## 3. 1/1 08:08 に 1 回だけ走るジョブ
```
  bootstrap rc=0 
```

## 4. 載ったことの証拠（print で見る）
```
  	path = /Users/ny/Library/LaunchAgents/com.dailyhack.publish-newyear-2027-oneshot.plist
  	state = not running
  	program = /bin/bash
  	runs = 0
  → **載っている**
```

## 取り消すとき
```bash
  launchctl bootout gui/501/com.dailyhack.publish-newyear-2027-oneshot; rm -f "/Users/ny/Library/LaunchAgents/com.dailyhack.publish-newyear-2027-oneshot.plist" "/Users/ny/.openclaw/workspace/scripts/publish-newyear-2027-oneshot.sh"
```

**LLM を呼んでいない（$0／回・$0／日・$0／月）。常駐させない。**
