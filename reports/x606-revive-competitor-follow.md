# 競合フォロワー経由のフォローを復活させる（2026-12-06 15:08 JST・$0）

## 1. スクリプト（捨てずに次の回へ）
```
バックアップ: .openclaw/workspace/scripts/competitor-follower-follow.js.bak-x606
OK 置き換えを書いた（一時ファイル）
置き換えた（構文 OK）
173:      // x606: 間隔の決まり（x-action-pacer）で空かなかったときは、残りの候補を捨てずにこの回を終える（次の回で続�
```

## 2. 起動時刻（1 日 2 回 → 6 回）
```
バックアップ: Library/LaunchAgents/ai.openclaw.competitor-follower-follow.plist.bak-x606
/Users/ny/Library/LaunchAgents/ai.openclaw.competitor-follower-follow.plist: OK
bootstrap rc=0 
→ 載っている（print で確認）
Array { Dict { Hour = 9 Minute = 38 } Dict { Hour = 11 Minute = 27 } Dict { Hour = 13 Minute = 44 } Dict { Hour = 16 Minute = 12 } Dict { Hour = 18 Minute = 31 } Dict { Hour = 20 Minute = 47 } } 
```

## 戻すとき
```bash
cp -p "/Users/ny/.openclaw/workspace/scripts/competitor-follower-follow.js.bak-x606" "/Users/ny/.openclaw/workspace/scripts/competitor-follower-follow.js"; launchctl bootout gui/501/ai.openclaw.competitor-follower-follow; cp -p "/Users/ny/Library/LaunchAgents/ai.openclaw.competitor-follower-follow.plist.bak-x606" "/Users/ny/Library/LaunchAgents/ai.openclaw.competitor-follower-follow.plist"; launchctl bootstrap gui/501 "/Users/ny/Library/LaunchAgents/ai.openclaw.competitor-follower-follow.plist"
```
