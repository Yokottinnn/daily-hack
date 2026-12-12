# 旧 testid の後付けを入れる（2026-12-12 22:01:32 JST）

## ① 目印の文
```
置いた: /Users/ny/.openclaw/workspace/lib/x-testid-shim.js (3030 bytes)
```

## ② playwright-core の newPage
```
newPage を書き換えた
構文 OK
require 成功
```

## ③ 確認（読むだけ・何も押さない）
```
フォロー中の一覧 {"UserCell":15,"unfollowBtn":12,"followBtn":0,"tweet":0,"tweetText":0,"userName":0,"like":0,"unlike":0,"reply":0,"shim":true}
ホーム {"UserCell":3,"unfollowBtn":0,"followBtn":0,"tweet":10,"tweetText":8,"userName":8,"like":8,"unlike":0,"reply":8,"shim":true}
```
何も押していない。LLM 不使用・$0。
