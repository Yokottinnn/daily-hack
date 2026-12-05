# 解除のペースを入れる（2026-12-05 23:58 JST・$0）

## 1. follow-balance（上限 20→6・大きいアカウントの段を外す）
```
バックアップ: Library/LaunchAgents/ai.openclaw.follow-balance.plist.bak-x594
    MIN_UNFOLLOW = 2
    MAX_UNFOLLOW = 6
    BIG_FOLLOWERS = 99999999
    GRACE_DAYS = 3
  bootstrap rc=0 
  → 載っている（print で確認）
		MAX_UNFOLLOW => 6
		BIG_FOLLOWERS => 99999999
```

## 2. mutual-prune（上限 8→2）
```
バックアップ: Library/LaunchAgents/ai.openclaw.mutual-prune.plist.bak-x594
    MAX_UNFOLLOW = 2
    GRACE_DAYS = 3
  bootstrap rc=0 
  → 載っている（print で確認）
		MAX_UNFOLLOW => 2
```

## 3. follower-snapshot.js（前日の 8 割未満は記録しない）
```
OK 置き換えを書いた（一時ファイル）
置き換えた（構文 OK）
```

## 戻すとき
```bash
for l in follow-balance mutual-prune; do launchctl bootout gui/501/ai.openclaw.$l; cp -p "/Users/ny/Library/LaunchAgents/ai.openclaw.$l.plist.bak-x594" "/Users/ny/Library/LaunchAgents/ai.openclaw.$l.plist"; launchctl bootstrap gui/501 "/Users/ny/Library/LaunchAgents/ai.openclaw.$l.plist"; done; cp -p "/Users/ny/.openclaw/workspace/scripts/follower-snapshot.js.bak-x594" "/Users/ny/.openclaw/workspace/scripts/follower-snapshot.js"
```
