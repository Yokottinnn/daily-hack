# 築地の12月を予約する（2026-12-06 14:44:05 JST・$0）

## 0. 予約時刻
```
  JST 2026-12-09 12:11 ／ UTC 2026-12-09T03:11:00.000Z ／ いまから 4167 分後
```

## 1. 画像 2 枚を origin/main から取る
```
  1-flyer.jpg        314860 bytes
  2-jiki.jpg         149530 bytes
  対象 2 枚 / 取れた 2 枚
```

## 2. 文面を確かめて積む
```
  [1/1] 文字 131 ／ 重み 246
  ALT: 1枚目 129字 ／ 2枚目 228字
OK 積んだ: x-news-20261209-tsukiji-december
```

## 3. 12/9 12:11 に 1 回だけ走るジョブ
```
  bootstrap rc=0 
```

## 4. 載ったことの証拠（print で見る）
```
  	path = /Users/ny/Library/LaunchAgents/com.dailyhack.publish-tsukiji-december-oneshot.plist
  	state = not running
  	program = /bin/bash
  	runs = 0
  → **載っている**
```

## 取り消すとき
```bash
  launchctl bootout gui/501/com.dailyhack.publish-tsukiji-december-oneshot; rm -f "/Users/ny/Library/LaunchAgents/com.dailyhack.publish-tsukiji-december-oneshot.plist" "/Users/ny/.openclaw/workspace/scripts/publish-tsukiji-december-oneshot.sh"
```

**LLM を呼んでいない（$0／回・$0／日・$0／月）。常駐させない。**
